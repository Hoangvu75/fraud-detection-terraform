# The payment events that Flink reads.
resource "aws_msk_cluster" "payments" {
  cluster_name           = "payments"
  kafka_version          = "3.9.x"
  number_of_broker_nodes = 2

  broker_node_group_info {
    instance_type   = "kafka.t3.small"
    client_subnets  = [for subnet in aws_subnet.private : subnet.id]
    security_groups = [aws_security_group.this.id]
    storage_info {
      ebs_storage_info {
        volume_size = 10
      }
    }
  }

  encryption_info {
    encryption_in_transit {
      client_broker = "PLAINTEXT"
      in_cluster    = false # the emulator has no TLS
    }
  }
}

# The names of the brokers are only known after creation, and External Secrets is how the cluster reads values of Terraform.
resource "aws_secretsmanager_secret" "kafka" {
  name = "fraud/kafka"
}

resource "aws_secretsmanager_secret_version" "kafka" {
  secret_id = aws_secretsmanager_secret.kafka.id
  secret_string = jsonencode({
    brokers = aws_msk_cluster.payments.bootstrap_brokers
  })
}
