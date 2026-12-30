resource "random_password" "dbx" {
  length  = 24
  special = false # it is typed into a login page
}

resource "aws_secretsmanager_secret" "dbx" {
  name = "fraud/dbx"
}

resource "aws_secretsmanager_secret_version" "dbx" {
  secret_id = aws_secretsmanager_secret.dbx.id
  secret_string = jsonencode({
    password = random_password.dbx.result
  })
}
