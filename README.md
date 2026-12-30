# Fraud Detection Terraform

Platform of a learning project, real-time card fraud detection, on [Floci](https://floci.io/), an emulator of AWS that runs in Docker on one computer.

| File | Creates |
|---|---|
| `aws/versions.tf` | Provider, version pins, and the S3 backend |
| `aws/network.tf` | VPC `10.0.0.0/16`, two private subnets, and one security group |
| `aws/storage.tf` | Buckets `fraud-lake`, `fraud-feast`, `fraud-code`, `fraud-mlflow`, `fraud-airflow` |
| `aws/kubernetes.tf` | EKS cluster `fraud` and its role |
| `aws/database.tf` | RDS PostgreSQL `mlflow` and the secret `fraud/mlflow-database` |
| `aws/dbx.tf` | The secret `fraud/dbx` |
| `aws/kafka.tf` | MSK cluster `payments` and the secret `fraud/kafka` |
| `aws/airflow.tf` | MWAA environment `fraud` |
| `aws/roles.tf` | Roles for Airflow, SageMaker training, and Flink |
| `aws/outputs.tf` | Kafka brokers, Airflow page, cluster name, database address |

The state lives in the bucket `fraud-tfstate` on Floci.

## Start

Requires Docker, the AWS CLI, Terraform 1.17 and kubectl.

```sh
./floci/up.sh
```

The script is safe to run again. Pass `-auto-approve` to apply without a question:

```sh
./floci/up.sh -auto-approve
```

`source floci/env.sh` points the AWS tools at Floci.

## Pages

| Page | Address |
|---|---|
| Floci console | http://localhost:4566/_floci/ui |
| Airflow | `./floci/airflow.sh` opens http://localhost:8700 |
| Flink | `./floci/flink.sh` opens http://localhost:8081 |
| Cluster pages | http://argocd.localhost and the other names on port 80 |

A merge does not apply by itself, because GitHub cannot reach this computer.
