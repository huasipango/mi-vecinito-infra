# Random password for database
resource "random_password" "db_password" {
  length  = 32
  special = true
}

# Random string for JWT secret
resource "random_password" "jwt_secret" {
  length  = 64
  special = false
}

# Database credentials secret
resource "aws_secretsmanager_secret" "db_credentials" {
  name_prefix             = "${var.project_name}-db-credentials-"
  description             = "Database credentials for Mi Vecinito"
  recovery_window_in_days = 0 # Set to 0 for demo to allow immediate deletion

  tags = {
    Name = "${var.project_name}-db-credentials"
  }
}

resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = aws_secretsmanager_secret.db_credentials.id
  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db_password.result
    host     = aws_db_instance.main.address
    port     = aws_db_instance.main.port
    dbname   = var.db_name
    engine   = "postgres"
  })
}

# JWT Secret
resource "aws_secretsmanager_secret" "jwt_secret" {
  name_prefix             = "${var.project_name}-jwt-secret-"
  description             = "JWT secret for Mi Vecinito authentication"
  recovery_window_in_days = 0 # Set to 0 for demo to allow immediate deletion

  tags = {
    Name = "${var.project_name}-jwt-secret"
  }
}

resource "aws_secretsmanager_secret_version" "jwt_secret" {
  secret_id = aws_secretsmanager_secret.jwt_secret.id
  secret_string = jsonencode({
    secret = random_password.jwt_secret.result
  })
}
