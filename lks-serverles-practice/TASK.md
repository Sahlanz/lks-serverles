# TASK: lks-serverles Terraform practice

Your job is to fill in every `____[n]____` blank in `terraform/*.tf`. Everything else (Lambda code, workflow, README) is already complete.

## How to work

1. Read `README.md`. The Resources table, Requirements, and Test sections are your spec.
2. Fill the blanks in this order: `main.tf`, `data.tf`, `messaging.tf`, `compute.tf`, `api.tf`, `monitoring.tf`, `outputs.tf`.
3. Check for leftover blanks: `Select-String -Path terraform\*.tf -Pattern "____"` should return nothing.
4. Validate without AWS credentials:
   ```powershell
   cd terraform
   terraform init -backend=false
   terraform validate
   ```
5. Push with `push-to-github.ps1`, then watch the Actions tab.
6. Test with curl (see README). Submit a complaint, then GET it by ID.

## Rules

- Do not use S3 Object Lock.
- Do not hardcode credentials. Secrets belong in GitHub Secrets.
- Keep the `lks-serverles-` prefix on all resource names.
- Use LabRole for every Lambda.
