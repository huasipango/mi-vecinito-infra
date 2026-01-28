# Mi Vecinito - Infraestructura AWS (Terraform)

Este repositorio contiene la infraestructura como código (IaC) para desplegar la aplicación bancaria "Mi Vecinito" en AWS utilizando Terraform.

## Arquitectura

La infraestructura incluye:

- **VPC** con subredes públicas, privadas y de base de datos en 2 zonas de disponibilidad
- **Application Load Balancer** para distribuir tráfico
- **ECS Fargate** para ejecutar contenedores sin gestión de servidores
- **RDS PostgreSQL** con Multi-AZ para alta disponibilidad
- **ECR** para almacenar imágenes de Docker
- **Secrets Manager** para gestión segura de credenciales
- **CloudWatch** con dashboard, alarmas y logs
- **Auto Scaling** para escalar automáticamente según demanda

## Requisitos Previos

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- AWS CLI configurado con credenciales
- Cuenta de AWS con permisos adecuados

## Configuración Inicial

### 1. Clonar el repositorio

```bash
git clone <repository-url>
cd terraform
```

### 2. Configurar variables

Copia el archivo de ejemplo y personaliza las variables:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edita `terraform.tfvars` con tus valores:

```hcl
aws_region = "us-east-1"
environment = "demo"
project_name = "mi-vecinito"

# GitHub Configuration (para CI/CD)
github_org = "tu-usuario-github"
github_repo = "mi-vecinito-app"
```

### 3. Inicializar Terraform

```bash
terraform init
```

## Despliegue

### Previsualizar cambios

```bash
terraform plan
```

### Aplicar infraestructura

```bash
terraform apply
```

Este comando creará toda la infraestructura en AWS. El proceso toma aproximadamente 10-15 minutos.

### Obtener outputs importantes

```bash
terraform output alb_url
terraform output ecr_repository_url
terraform output cloudwatch_dashboard_name
```

## Recursos Creados

### Red y Seguridad
- 1 VPC con CIDR 10.0.0.0/16
- 2 Subredes públicas (para ALB)
- 2 Subredes privadas (para ECS)
- 2 Subredes de base de datos (aisladas)
- 2 NAT Gateways (alta disponibilidad)
- Security Groups configurados con principio de mínimo privilegio

### Computación
- ECS Cluster con Fargate
- ECS Service con 2 tareas (mínimo)
- Auto Scaling: 2-10 tareas basado en CPU (70%) y Memoria (80%)
- Application Load Balancer con health checks

### Base de Datos
- RDS PostgreSQL db.t3.micro
- Multi-AZ para alta disponibilidad
- Backups automáticos (7 días de retención)
- Cifrado en reposo
- Enhanced Monitoring activado

### Monitoreo
- CloudWatch Dashboard con métricas de ECS, ALB y RDS
- 7 alarmas configuradas:
  - CPU alto en ECS (>80%)
  - Memoria alta en ECS (>80%)
  - Targets no saludables en ALB
  - Errores 5xx en ALB
  - CPU alto en RDS (>75%)
  - Almacenamiento bajo en RDS (<2GB)
  - Conexiones altas en RDS (>80)

### Seguridad
- Secrets Manager para credenciales de DB y JWT
- IAM Roles con políticas de mínimo privilegio
- GitHub OIDC para CI/CD sin claves permanentes

## Configuración de CI/CD

### 1. Configurar GitHub OIDC

Después de aplicar Terraform, obtén el ARN del rol:

```bash
terraform output github_actions_role_arn
```

### 2. Añadir secreto en GitHub

Ve a tu repositorio de la aplicación en GitHub:
- Settings > Secrets and variables > Actions
- Añade un nuevo secret:
  - Nombre: `AWS_ROLE_ARN`
  - Valor: El ARN del rol obtenido arriba

## Acceso a la Aplicación

Una vez desplegada la infraestructura y la aplicación:

1. Obtén la URL del ALB:
   ```bash
   terraform output alb_url
   ```

2. Espera unos minutos para que el servicio de ECS esté saludable

3. Accede a la URL en tu navegador

## Monitoreo

### Ver Dashboard de CloudWatch

```bash
# Obtener nombre del dashboard
terraform output cloudwatch_dashboard_name

# Abrir en la consola de AWS
aws cloudwatch get-dashboard --dashboard-name $(terraform output -raw cloudwatch_dashboard_name)
```

O accede directamente desde la consola de AWS:
- CloudWatch > Dashboards > mi-vecinito-dashboard

### Ver Logs de la Aplicación

```bash
# Logs del servicio ECS
aws logs tail /ecs/mi-vecinito --follow
```

## Actualización de la Infraestructura

```bash
# 1. Hacer cambios en los archivos .tf

# 2. Previsualizar cambios
terraform plan

# 3. Aplicar cambios
terraform apply
```

## Destrucción de Recursos

⚠️ **ADVERTENCIA**: Esto eliminará toda la infraestructura y datos.

```bash
terraform destroy
```

## Costos Estimados

Costos mensuales aproximados (región us-east-1):

| Recurso | Costo mensual (USD) |
|---------|---------------------|
| RDS db.t3.micro | $15-30 |
| ECS Fargate (2 tareas, 0.5 vCPU, 1GB) | $30 |
| Application Load Balancer | $16 |
| NAT Gateway (2) | $32 |
| Data Transfer | $5-10 |
| CloudWatch | $1-5 |
| **Total** | **$99-123** |

### Optimización de Costos

Para reducir costos en demos/desarrollo:
- Usa 1 NAT Gateway en lugar de 2
- Considera VPC Endpoints para ECR/Secrets Manager (ahorra ~$30/mes)
- Reduce el número mínimo de tareas de ECS a 1
- Usa db.t3.micro o t4g.micro para RDS

## Resolución de Problemas

### Error: "Error creating DB Instance"
- Verifica que la cuota de RDS en tu cuenta AWS no esté excedida
- Asegúrate de que las subredes de base de datos estén en diferentes AZ

### Error: "Error creating ECS Service"
- Verifica que la imagen de Docker exista en ECR
- Revisa los logs de CloudWatch del ECS Task

### Las tareas de ECS no inician
- Verifica las credenciales en Secrets Manager
- Revisa los logs: `aws logs tail /ecs/mi-vecinito --follow`
- Verifica la conectividad de red (NAT Gateway, Security Groups)

## Estructura de Archivos

```
terraform/
├── main.tf              # Configuración del provider
├── variables.tf         # Variables de entrada
├── outputs.tf          # Valores de salida
├── vpc.tf              # VPC, subredes, security groups
├── rds.tf              # Base de datos PostgreSQL
├── ecs.tf              # ECS cluster, service, task definition
├── ecr.tf              # Container registry
├── alb.tf              # Application Load Balancer
├── iam.tf              # Roles y políticas IAM
├── cloudwatch.tf       # Dashboard, alarmas, logs
├── secrets.tf          # Secrets Manager
├── .gitignore
├── terraform.tfvars.example
└── README.md
```

## Soporte

Para problemas o preguntas:
1. Revisa los logs de CloudWatch
2. Verifica el estado de los recursos en la consola de AWS
3. Consulta la documentación de Terraform AWS Provider

## Licencia

Este proyecto es parte de una demo educativa para la charla "Arquitecturas DevOps y Cloud Computing para Sistemas Escalables y Seguros".
