set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Helper functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if .env file exists
check_env_file() {
    if [ ! -f .env ]; then
        log_error ".env file not found. Please copy .env.example to .env and configure it."
        exit 1
    fi
    log_success ".env file found"
}

# Load environment variables
load_env() {
    if [ -f .env ]; then
        export $(cat .env | grep -v '^#' | xargs)
        log_info "Environment variables loaded"
    fi
}

# Setup Google Cloud APIs
setup_google_apis() {
    log_info "Setting up Google Cloud APIs..."
    
    if ! command -v gcloud &> /dev/null; then
        log_warning "Google Cloud CLI not found. Please install it manually."
        log_info "Visit: https://cloud.google.com/sdk/docs/install"
        return 1
    fi
    
    # Enable required APIs
    log_info "Enabling Google Drive API..."
    gcloud services enable drive.googleapis.com
    
    log_info "Enabling Google Sheets API..."
    gcloud services enable sheets.googleapis.com
    
    log_success "Google APIs enabled successfully"
}

# Test webhook connectivity
test_webhook() {
    log_info "Testing webhook connectivity..."
    
    load_env
    
    if [ -z "$WHATSAPP_PHONE_NUMBER_ID" ] || [ -z "$WHATSAPP_ACCESS_TOKEN" ]; then
        log_error "WhatsApp credentials not found in .env file"
        return 1
    fi
    
    # Test webhook URL
    WEBHOOK_URL="http://localhost:5678/webhook/whatsapp-drive-assistant"
    
    log_info "Testing webhook at: $WEBHOOK_URL"
    
    # Send test payload
    curl -X POST "$WEBHOOK_URL" \
        -H "Content-Type: application/json" \
        -d '{
            "entry": [{
                "changes": [{
                    "value": {
                        "messages": [{
                            "from": "test_user",
                            "text": {"body": "LIST test"}
                        }]
                    }
                }]
            }]
        }' \
        --silent --output /dev/null --write-out "HTTP Status: %{http_code}\n"
    
    if [ $? -eq 0 ]; then
        log_success "Webhook test completed"
    else
        log_error "Webhook test failed"
    fi
}

# Backup n8n workflows and data
backup_workflows() {
    log_info "Creating backup of n8n workflows and data..."
    
    BACKUP_DIR="backups/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    
    # Backup workflows
    if [ -d "workflows" ]; then
        cp -r workflows "$BACKUP_DIR/"
        log_info "Workflows backed up"
    fi
    
    # Backup Docker volume data
    docker run --rm -v whatsapp_driven_org_n8n_data:/data -v "$(pwd)/$BACKUP_DIR":/backup alpine tar czf /backup/n8n_data.tar.gz -C /data .
    
    # Backup configuration files
    cp .env "$BACKUP_DIR/" 2>/dev/null || log_warning ".env file not found for backup"
    cp docker-compose.yml "$BACKUP_DIR/"
    cp *.json "$BACKUP_DIR/" 2>/dev/null || log_warning "No JSON workflow files found"
    
    log_success "Backup created at: $BACKUP_DIR"
}

# Restore from backup
restore_backup() {
    if [ -z "$1" ]; then
        log_error "Please specify backup directory: ./helper-scripts.sh restore_backup backups/20231201_120000"
        return 1
    fi
    
    BACKUP_DIR="$1"
    
    if [ ! -d "$BACKUP_DIR" ]; then
        log_error "Backup directory not found: $BACKUP_DIR"
        return 1
    fi
    
    log_info "Restoring from backup: $BACKUP_DIR"
    
    # Stop n8n
    docker-compose down
    
    # Restore Docker volume data
    if [ -f "$BACKUP_DIR/n8n_data.tar.gz" ]; then
        docker run --rm -v whatsapp_driven_org_n8n_data:/data -v "$(pwd)/$BACKUP_DIR":/backup alpine tar xzf /backup/n8n_data.tar.gz -C /data
        log_info "n8n data restored"
    fi
    
    # Restore configuration files
    if [ -f "$BACKUP_DIR/.env" ]; then
        cp "$BACKUP_DIR/.env" .
        log_info "Environment file restored"
    fi
    
    # Start n8n
    docker-compose up -d
    
    log_success "Restore completed"
}

# Check system requirements
check_requirements() {
    log_info "Checking system requirements..."
    
    # Check Docker
    if ! command -v docker &> /dev/null; then
        log_error "Docker not found. Please install Docker."
        return 1
    fi
    log_success "Docker found: $(docker --version)"
    
    # Check Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        log_error "Docker Compose not found. Please install Docker Compose."
        return 1
    fi
    log_success "Docker Compose found: $(docker-compose --version)"
    
    # Check curl
    if ! command -v curl &> /dev/null; then
        log_warning "curl not found. Some features may not work."
    else
        log_success "curl found"
    fi
    
    log_success "System requirements check completed"
}

# Monitor n8n logs
monitor_logs() {
    log_info "Monitoring n8n logs (Press Ctrl+C to stop)..."
    docker-compose logs -f n8n
}

# Reset n8n data (WARNING: This will delete all workflows and data)
reset_n8n() {
    log_warning "This will delete ALL n8n workflows and data!"
    read -p "Are you sure? Type 'yes' to continue: " confirm
    
    if [ "$confirm" != "yes" ]; then
        log_info "Reset cancelled"
        return 0
    fi
    
    log_info "Stopping n8n..."
    docker-compose down
    
    log_info "Removing n8n data volume..."
    docker volume rm whatsapp_driven_org_n8n_data 2>/dev/null || true
    
    log_info "Starting fresh n8n instance..."
    docker-compose up -d
    
    log_success "n8n reset completed. You can now create a new account."
}

# Update workflow files
update_workflows() {
    log_info "Updating workflow files from latest versions..."
    
    # This would typically pull from a git repository or download from a URL
    # For now, just list available workflows
    
    log_info "Available workflow files:"
    ls -la *.json 2>/dev/null || log_warning "No workflow JSON files found"
    
    log_info "To update workflows:"
    log_info "1. Import the latest JSON file in n8n"
    log_info "2. Or replace the existing JSON files with new versions"
}

# Show usage information
show_usage() {
    echo "WhatsApp-Driven Google Drive Assistant - Helper Scripts"
    echo ""
    echo "Usage: $0 [command]"
    echo ""
    echo "Commands:"
    echo "  check_requirements  - Check system requirements"
    echo "  setup_google_apis   - Setup Google Cloud APIs"
    echo "  test_webhook        - Test webhook connectivity"
    echo "  backup_workflows    - Backup n8n workflows and data"
    echo "  restore_backup DIR  - Restore from backup directory"
    echo "  monitor_logs        - Monitor n8n logs in real-time"
    echo "  reset_n8n          - Reset n8n data (WARNING: Deletes everything)"
    echo "  update_workflows    - Update workflow files"
    echo "  help               - Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 check_requirements"
    echo "  $0 backup_workflows"
    echo "  $0 restore_backup backups/20231201_120000"
}

# Main script logic
main() {
    case "${1:-help}" in
        "check_requirements")
            check_requirements
            ;;
        "setup_google_apis")
            setup_google_apis
            ;;
        "test_webhook")
            test_webhook
            ;;
        "backup_workflows")
            backup_workflows
            ;;
        "restore_backup")
            restore_backup "$2"
            ;;
        "monitor_logs")
            monitor_logs
            ;;
        "reset_n8n")
            reset_n8n
            ;;
        "update_workflows")
            update_workflows
            ;;
        "help"|*)
            show_usage
            ;;
    esac
}

# Run main function with all arguments
main "$@"