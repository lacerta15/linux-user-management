# linux-user-management
User provisioning, bulk management, sudo configuration, and access auditing.

## Scripts
| Script | Purpose |
|--------|---------|
| `scripts/user_audit.sh` | Audit all users: last login, sudo access, locked status |
| `scripts/bulk_create.sh` | Create users in bulk from CSV |
| `scripts/expire_inactive.sh` | Lock/expire users inactive > N days |
| `scripts/sudo_audit.sh` | Audit sudoers and privileged access |
