# PostgreSQL for MLflow and for Airflow.
locals {
  databases = toset(["mlflow", "airflow"])
}

resource "random_password" "this" {
  for_each = local.databases

  length  = 32
  special = false # the password is written into a URI, which special characters would break
}

resource "aws_db_subnet_group" "this" {
  for_each = local.databases

  name       = each.key
  subnet_ids = [for subnet in aws_subnet.private : subnet.id]
}

resource "aws_db_instance" "this" {
  for_each = local.databases

  identifier     = each.key
  engine         = "postgres"
  engine_version = "18" # newest major version that is generally available
  instance_class = "db.t4g.micro"

  allocated_storage = 20
  db_name           = each.key
  username          = each.key
  password          = random_password.this[each.key].result

  db_subnet_group_name   = aws_db_subnet_group.this[each.key].name
  vpc_security_group_ids = [aws_security_group.this.id]

  skip_final_snapshot       = false
  final_snapshot_identifier = each.key
  deletion_protection       = true
}

resource "aws_secretsmanager_secret" "this" {
  for_each = local.databases

  name = "fraud/${each.key}-database"
}

resource "aws_secretsmanager_secret_version" "this" {
  for_each = local.databases

  secret_id = aws_secretsmanager_secret.this[each.key].id
  secret_string = jsonencode({
    uri      = "postgresql://${each.key}:${random_password.this[each.key].result}@${aws_db_instance.this[each.key].address}:${aws_db_instance.this[each.key].port}/${each.key}"
    host     = aws_db_instance.this[each.key].address
    port     = tostring(aws_db_instance.this[each.key].port)
    username = aws_db_instance.this[each.key].username
    password = random_password.this[each.key].result
    dbname   = aws_db_instance.this[each.key].db_name
  })
}

moved {
  from = random_password.mlflow
  to   = random_password.this["mlflow"]
}

moved {
  from = aws_db_subnet_group.mlflow
  to   = aws_db_subnet_group.this["mlflow"]
}

moved {
  from = aws_db_instance.mlflow
  to   = aws_db_instance.this["mlflow"]
}

moved {
  from = aws_secretsmanager_secret.mlflow
  to   = aws_secretsmanager_secret.this["mlflow"]
}

moved {
  from = aws_secretsmanager_secret_version.mlflow
  to   = aws_secretsmanager_secret_version.this["mlflow"]
}
