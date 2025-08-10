# WhatsApp-Driven Google Drive Assistant

A complete n8n workflow that enables WhatsApp Cloud API-based Google Drive operations including listing, deleting, moving files, and generating AI-powered document summaries.

## 🚀 Features

- **LIST** - List files in Google Drive folders with path support
- **DELETE** - Delete files with confirmation safety mechanism
- **MOVE** - Move files between folders with full path support
- **SUMMARY** - Generate AI summaries using OpenAI GPT-4o
- **Audit Logging** - All operations logged to Google Sheets
- **Error Handling** - Comprehensive error handling and user feedback
- **Path Support** - Full folder path operations like `/ProjectX/report.pdf`

## 📋 Prerequisites

1. **WhatsApp Cloud API** - Facebook Developer Account with WhatsApp Business API
2. **Google Cloud Project** with Drive and Sheets APIs enabled
3. **OpenAI API Key** with GPT-4o access and sufficient credits
4. **Docker** and **Docker Compose** installed
5. **n8n** running instance

## ⚡ Quick Setup

### 1. Clone and Configure

```bash
git clone <your-repo>
cd whatsapp-drive-assistant
cp .env.example .env
```

Edit `.env` with your credentials:
```env
OPENAI_API_KEY=your_openai_api_key_here
GOOGLE_CLIENT_ID=your_google_client_id
GOOGLE_CLIENT_SECRET=your_google_client_secret
GOOGLE_SHEET_ID=your_google_sheet_id
WHATSAPP_PHONE_NUMBER_ID=your_whatsapp_phone_number_id
WHATSAPP_ACCESS_TOKEN=your_whatsapp_access_token
N8N_BASIC_AUTH_ACTIVE=false
```

### 2. Start n8n

```bash
docker-compose up -d
```

Access n8n at: http://localhost:5678

### 3. Import Workflow

1. Create new n8n account (signup page will appear)
2. Click "Import from File"
3. Upload `whatsapp_cloud_complete.json`

### 4. Configure Credentials

#### Google Drive OAuth2:
1. Go to Credentials → Add Credential → Google Drive OAuth2 API
2. Name: `Google Drive OAuth`
3. Add your Google OAuth2 credentials from Google Cloud Console

#### Google Sheets OAuth2:
1. Go to Credentials → Add Credential → Google Sheets OAuth2 API  
2. Name: `Google Sheets OAuth`
3. Add your Google OAuth2 credentials

#### OpenAI API:
1. Go to Credentials → Add Credential → OpenAI API
2. Name: `OpenAI API Key`
3. Add your OpenAI API key with GPT-4o access

### 5. Setup Google Sheets Audit Log

1. Create a Google Sheet for audit logging
2. Add headers in row 1: `Sender | Command | FileName | FolderPath | Timestamp`
3. Get Sheet ID from URL: `https://docs.google.com/spreadsheets/d/SHEET_ID/edit`
4. Update `GOOGLE_SHEET_ID` in `.env` file

### 6. Configure WhatsApp Cloud API Webhook

1. Get your n8n webhook URL: `https://your-domain.com/webhook/whatsapp-drive-assistant`
2. For local testing: Use ngrok to expose localhost
3. In Facebook Developer Console → WhatsApp → Configuration
4. Set webhook URL and verify token
5. Subscribe to `messages` webhook field

## 💬 Usage Commands

Send these commands via WhatsApp:

### Basic Commands:
- `LIST ProjectX` - List files containing "ProjectX"
- `DELETE report.pdf` - Request deletion of report.pdf
- `CONFIRM report.pdf` - Confirm deletion
- `MOVE report.pdf Archive` - Move report.pdf to Archive folder
- `SUMMARY ProjectX` - Generate AI summaries of files containing "ProjectX"

### Path-Based Commands (Enhanced):
- `LIST /ProjectX` - List files in ProjectX folder
- `DELETE /ProjectX/report.pdf` - Delete specific file with full path
- `MOVE /ProjectX/report.pdf /Archive` - Move with full paths
- `SUMMARY /ProjectX` - Summarize all files in ProjectX folder
- `CONFIRM /ProjectX/report.pdf` - Confirm deletion with full path

## 🔒 Security Features

- **Delete Confirmation**: Requires explicit CONFIRM command before deletion
- **Audit Logging**: All operations logged with timestamp and user info
- **Error Handling**: Comprehensive error messages and logging
- **OAuth2**: Secure Google Drive access with proper scopes
- **Path Validation**: Prevents unauthorized access outside user's drive

## 🛠️ Troubleshooting

### Common Issues:

1. **Webhook not receiving messages**
   - Check WhatsApp Cloud API webhook configuration
   - Ensure n8n is accessible from internet (use ngrok for local testing)
   - Verify webhook URL format and HTTPS requirement

2. **Google Drive access denied**
   - Verify OAuth2 credentials are correctly configured
   - Check Google Cloud Console API permissions
   - Enable Drive and Sheets APIs in Google Cloud Console

3. **OpenAI summarization fails**
   - Verify API key is valid and has sufficient credits
   - Check if you have access to GPT-4o model
   - Monitor usage at https://platform.openai.com/usage

4. **Google Sheets logging errors**
   - Ensure sheet has proper headers in row 1
   - Check sheet permissions and sharing settings
   - Verify Google Sheets API is enabled

### Testing Locally:

```bash
# Use ngrok to expose local n8n
ngrok http 5678

# Update WhatsApp webhook with ngrok URL
# https://your-ngrok-url.ngrok.io/webhook/whatsapp-drive-assistant
```

## 📁 File Structure

```
whatsapp-drive-assistant/
├── whatsapp_cloud_complete.json     # Complete n8n workflow
├── docker-compose.yml               # Docker configuration
├── .env                             # Environment variables (configured)
├── .env.example                     # Environment variables template
├── README.md                        # Complete documentation
└── helper-scripts.sh                # Utility scripts for setup
```

## 🏗️ Workflow Architecture

1. **Webhook** receives WhatsApp messages from Facebook Graph API
2. **Parse Command** extracts command and arguments with path support
3. **Command Router** directs to appropriate Google Drive operation
4. **Safety Checks** for delete operations with confirmation requirement
5. **AI Processing** for document summarization using OpenAI GPT-4o
6. **Audit Logging** to Google Sheets with detailed tracking
7. **Response** sent back via WhatsApp Cloud API

## 🚀 Production Deployment

For production deployment:

1. **Use proper domain** with SSL certificate for webhooks
2. **Secure credentials** using n8n's credential management
3. **Set up monitoring** and alerting for workflow failures
4. **Configure backup** for n8n data volume
5. **Use environment-specific** Google Cloud projects
6. **Implement rate limiting** for OpenAI API calls
7. **Set up log rotation** for audit logs

## 📊 Monitoring & Analytics

- **n8n Execution Logs** - Monitor workflow executions
- **Google Sheets Audit Log** - Track all user commands and operations
- **OpenAI Usage Dashboard** - Monitor API usage and costs
- **WhatsApp Cloud API Analytics** - Track message delivery and engagement

## 🔧 Helper Scripts

Use the included helper script for easier setup and maintenance:

```bash
# Check system requirements
./helper-scripts.sh check_requirements

# Setup Google APIs and credentials
./helper-scripts.sh setup_google_apis

# Test webhook connectivity
./helper-scripts.sh test_webhook

# Backup workflows and data
./helper-scripts.sh backup_workflows

# Monitor n8n logs
./helper-scripts.sh monitor_logs

# Reset n8n (WARNING: Deletes all data)
./helper-scripts.sh reset_n8n
```

## 📞 Support

For issues and questions:

1. **Check n8n execution logs** for detailed error information
2. **Verify all credentials** are properly configured and valid
3. **Test individual nodes** in n8n editor for debugging
4. **Check Google Sheets audit log** for operation history
5. **Monitor OpenAI usage** for quota and billing issues

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📈 Roadmap

- [ ] Support for more file types (images, videos)
- [ ] Batch operations for multiple files
- [ ] Integration with other cloud storage providers
- [ ] Advanced AI features (document Q&A, content analysis)
- [ ] Web dashboard for workflow management
- [ ] Multi-language support for commands