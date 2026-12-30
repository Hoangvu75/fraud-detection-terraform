# Fixed values, because the chart would otherwise make new ones at every render and sign everybody out.
resource "random_password" "airflow" {
  length  = 24
  special = false
}

resource "random_id" "fernet" {
  byte_length = 32
}

resource "random_password" "api" {
  length  = 48
  special = false
}

resource "random_password" "jwt" {
  length  = 48
  special = false
}

resource "aws_secretsmanager_secret" "airflow" {
  name = "fraud/airflow"
}

resource "aws_secretsmanager_secret_version" "airflow" {
  secret_id = aws_secretsmanager_secret.airflow.id
  secret_string = jsonencode({
    password       = random_password.airflow.result
    fernet_key     = "${random_id.fernet.b64_url}="
    api_secret_key = random_password.api.result
    jwt_secret     = random_password.jwt.result
  })
}
