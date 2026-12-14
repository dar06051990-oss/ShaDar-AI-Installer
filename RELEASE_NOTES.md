# ShaDar AI Installer v0.2.26 Preview

- Recreate local venvs in place without saving the old environment. The existing confirmation, path/process safety checks and PyTorch selection remain. No automatic rollback.
- Replacing extensions/custom nodes no longer retains the previous component folder. The source is staged before the confirmed replacement. Export package lists and settings archives manually; PyTorch changes record previous versions only in the normal log.

Existing automatic backups are not deleted by the update. A previous environment is permanently deleted when you confirm in-place recreation. Windows syntax is checked in CI; full hardware testing is separate.
