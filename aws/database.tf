# PostgreSQL for MLflow: scores, parameters and the model registry.
resource "random_password" "mlflow" {
  length  = 32
  special = false # the password is written into a URI, which special characters would break
}

resource "aws_db_subnet_group" "mlflow" {
  name       = "mlflow"
  subnet_ids = [for subnet in aws_subnet.private : subnet.id]
}

resource "aws_db_instance" "mlflow" {
  identifier     = "mlflow"
  engine         = "postgres"
  engine_version = "18" # newest major version that is generally available
  instance_class = "db.t4g.micro"

  allocated_storage = 20
  db_name           = "mlflow"
  username          = "mlflow"
  password          = random_password.mlflow.result

  db_subnet_group_name   = aws_db_subnet_group.mlflow.name
  vpc_security_group_ids = [aws_security_group.this.id]

  skip_final_snapshot       = false
  final_snapshot_identifier = "mlflow"
  deletion_protection       = true
}

resource "aws_secretsmanager_secret" "mlflow" {
  name = "fraud/mlflow-database"
}

resource "aws_secretsmanager_secret_version" "mlflow" {
  secret_id = aws_secretsmanager_secret.mlflow.id
  secret_string = jsonencode({
    uri      = "postgresql://mlflow:${random_password.mlflow.result}@${aws_db_instance.mlflow.address}:${aws_db_instance.mlflow.port}/mlflow"
    host     = aws_db_instance.mlflow.address
    port     = tostring(aws_db_instance.mlflow.port)
    username = aws_db_instance.mlflow.username
    password = random_password.mlflow.result
    dbname   = aws_db_instance.mlflow.db_name
  })
}
