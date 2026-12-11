# 9. RDS PostgreSQL

Single-AZ PostgreSQL 16 на `db.t3.micro` з 20 ГБ сховища. Доступ до порту 5432 обмежено однією IPv4-адресою. RDS керує паролем у Secrets Manager. Клас сумісний із Free Tier, але застосування пільг залежить від акаунта. Secrets Manager може тарифікуватися. [RDS Free Tier](https://aws.amazon.com/rds/free/), [ціни Secrets Manager](https://aws.amazon.com/secrets-manager/pricing/).

Перед запуском потрібні AWS CLI v2, Terraform та авторизований AWS-профіль. Виберіть профіль через `AWS_PROFILE`. Регіон за замовчуванням — `us-east-1`. Потрібні `psql`, `jq` і дозвіл читати секрет RDS.

```sh
export TF_VAR_client_cidr='203.0.113.10/32' # Замініть на свою публічну IPv4-адресу.
terraform init
terraform apply
curl -fsS https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem -o rds-ca.pem
region=$(terraform output -raw region)
secret_json=$(aws secretsmanager get-secret-value --region "$region" \
  --secret-id "$(terraform output -raw secret_arn)" --query SecretString --output text)
PGPASSWORD=$(printf '%s' "$secret_json" | jq -er .password) \
  PGSSLMODE=verify-full PGSSLROOTCERT="$PWD/rds-ca.pem" \
  psql -X -v ON_ERROR_STOP=1 -h "$(terraform output -raw host)" \
  -U "$(terraform output -raw username)" -d "$(terraform output -raw database)" -f demo.sql
unset secret_json
```

Зробіть знімок інформації про TLS-підключення й результату `SELECT`.

## Видалення ресурсів

Після демонстрації виконайте `terraform destroy` у цьому каталозі. Виконуйте команду лише для стану цього навчального проєкту.
 Налаштування навчальної БД пропускає фінальний знімок під час видалення.

## Підтвердження роботи

- [TLS-підключення через psql і результат SELECT](evidence/query.png)
