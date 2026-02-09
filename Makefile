.PHONY: help setup setup-kind build deploy monitor clean logs

CLUSTER_NAME=hello-argocd
APP_NAME=hello-world
APP_VERSION=1.0
NAMESPACE=hello-world

help:
	@echo "Hello World with ArgoCD & Argo Rollouts"
	@echo "========================================"
	@echo ""
	@echo "Available targets:"
	@echo "  make setup              - Run complete setup (recommended)"
	@echo "  make setup-kind         - Create Kind cluster"
	@echo "  make build              - Build Docker image"
	@echo "  make load               - Load image into cluster"
	@echo "  make deploy             - Deploy with standard Deployment"
	@echo "  make deploy-rollout     - Deploy with Argo Rollouts"
	@echo "  make deploy-argocd      - Deploy with ArgoCD"
	@echo "  make argocd-ui          - Port-forward ArgoCD UI (8080)"
	@echo "  make app-ui             - Port-forward app (5000)"
	@echo "  make logs               - Stream application logs"
	@echo "  make monitor            - Show cluster status"
	@echo "  make clean              - Delete Kind cluster"
	@echo ""
	@echo "Example:"
	@echo "  make setup              # Complete setup in one command"
	@echo "  make monitor            # Check status"
	@echo "  make logs               # Watch logs"

setup: setup-kind build load setup-argocd setup-rollouts deploy
	@echo "✅ Complete setup finished!"

setup-kind:
	@echo "📋 Setting up Kind cluster..."
	@bash scripts/setup-kind.sh

setup-argocd:
	@echo "📋 Setting up ArgoCD..."
	@bash scripts/setup-argocd.sh

setup-rollouts:
	@echo "📋 Setting up Argo Rollouts..."
	@bash scripts/setup-rollouts.sh

build:
	@echo "🐳 Building Docker image..."
	@docker build -t $(APP_NAME):$(APP_VERSION) ./app
	@echo "✅ Image built: $(APP_NAME):$(APP_VERSION)"

load: build
	@echo "📦 Loading image into cluster..."
	@kind load docker-image $(APP_NAME):$(APP_VERSION) --name $(CLUSTER_NAME)
	@echo "✅ Image loaded into cluster"

deploy: load
	@echo "🚀 Deploying application..."
	@kubectl apply -f k8s/namespace.yaml
	@kubectl apply -f k8s/deployment.yaml
	@kubectl apply -f k8s/service.yaml
	@echo "✅ Application deployed"
	@echo ""
	@echo "Access application:"
	@echo "  kubectl port-forward svc/hello-world -n $(NAMESPACE) 5000:80"
	@echo "  Open: http://localhost:5000"

deploy-rollout: load
	@echo "🚀 Deploying with Argo Rollouts..."
	@kubectl apply -f k8s/namespace.yaml
	@kubectl apply -f rollouts/rollout.yaml
	@echo "✅ Rollout deployed"
	@echo ""
	@echo "Monitor rollout:"
	@echo "  kubectl argo rollouts watch hello-world -n $(NAMESPACE)"

deploy-argocd:
	@echo "🚀 Deploying with ArgoCD..."
	@kubectl apply -f argocd/application.yaml
	@echo "✅ ArgoCD application created"

argocd-ui:
	@echo "🌐 Starting ArgoCD port-forward (8080)..."
	@echo "Opening https://localhost:8080"
	@echo "Username: admin"
	@echo "Password: run 'kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath=\"{.data.password}\" | base64 -d'"
	@kubectl port-forward svc/argocd-server -n argocd 8080:443

app-ui:
	@echo "🌐 Starting app port-forward (5000)..."
	@echo "Opening http://localhost:5000"
	@kubectl port-forward svc/hello-world -n $(NAMESPACE) 5000:80

logs:
	@echo "📊 Streaming application logs..."
	@kubectl logs -n $(NAMESPACE) -l app=hello-world -f

monitor:
	@bash scripts/monitor.sh

clean:
	@bash scripts/cleanup.sh

.DEFAULT_GOAL := help
