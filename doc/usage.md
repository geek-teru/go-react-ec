- シークレットを登録するコマンド

```
for s in member catalog cart promotion order; do
  aws secretsmanager create-secret \
    --region ap-northeast-1 \
    --name "sample-ec/prod/${s}-api" \
    --secret-string "{\"DB_USER\":\"${s}_app\",\"DB_PASSWORD\":\"$(openssl rand -hex 24)\"}" \
    --query Name --output text
done
```

- DB初期化タスク実行

```
CLUSTER=$(terraform output -raw ecs_cluster_name)
TASK_DEFINITION=$(terraform output -raw db_init_task_definition_arn)
LOG_GROUP=$(terraform output -raw db_init_log_group_name)
SUBNETS=$(terraform output -json private_app_subnet_ids)
SECURITY_GROUP=$(terraform output -json db_init_security_group_id)
NETWORK_CONFIGURATION="{\"awsvpcConfiguration\":{\"subnets\":$SUBNETS,\"securityGroups\":[$SECURITY_GROUP],\"assignPublicIp\":\"DISABLED\"}}"

printf '%s\n' "$CLUSTER" "$TASK_DEFINITION" "$LOG_GROUP" "$NETWORK_CONFIGURATION"

TASK_ARN=$(aws ecs run-task \
  --cluster "$CLUSTER" \
  --task-definition "$TASK_DEFINITION" \
  --launch-type FARGATE \
  --network-configuration "$NETWORK_CONFIGURATION" \
  --query 'tasks[0].taskArn' --output text)
echo "$TASK_ARN"


aws ecs wait tasks-stopped --cluster "$CLUSTER" --tasks "$TASK_ARN"

aws logs tail "$LOG_GROUP" --log-stream-names "db-init/db-init/${TASK_ARN##*/}" --since 1h

aws ecs describe-tasks --cluster "$CLUSTER" --tasks "$TASK_ARN" \
  --query 'tasks[0].{stoppedReason:stoppedReason,exitCode:containers[0].exitCode,reason:containers[0].reason}'
```
