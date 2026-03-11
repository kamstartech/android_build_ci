# LineageOS 22.2 NetHunter CI Build System

Automated ROM build pipeline for **LineageOS 22.2 + Kali NetHunter** on Xiaomi Mi Mix 3 (perseus), powered by [Cirrus CI](https://cirrus-ci.com/) with Google Drive for artifact storage.

## Architecture

```
Push to any custom repo
  ↓
Cirrus CI triggers build
  ↓
┌─────────────────────────────────┐
│  1. Install build dependencies  │
│  2. Restore ccache from GDrive  │
│  3. repo init LineageOS 22.2    │
│  4. Apply local manifest        │
│  5. repo sync                   │
│  6. lunch + mka bacon           │
│  7. Upload ROM ZIP to GDrive    │
│  8. Upload ccache to GDrive     │
└─────────────────────────────────┘
```

## Custom Repos (via local manifest)

| Path | Repo | Changes |
|------|------|---------|
| `device/xiaomi/perseus` | [android_device_xiaomi_perseus](https://github.com/kamstartech/android_device_xiaomi_perseus) | NetHunter scripts, phosh-app, SEPolicy, build configs |
| `kernel/xiaomi/sdm845` | [android_kernel_xiaomi_sdm845](https://github.com/kamstartech/android_kernel_xiaomi_sdm845) | Namespace/cgroup configs, kexec support |
| `system/core` | [android_system_core](https://github.com/kamstartech/android_system_core) | SELinux init, fs_config modifications |
| `frameworks/base` | [android_frameworks_base](https://github.com/kamstartech/android_frameworks_base) | SystemUI Linux restart option |
| `external/libhybris` | [android_external_libhybris](https://github.com/kamstartech/android_external_libhybris) | Android 15 compatibility updates |

## Setup

### 1. Enable Cirrus CI

1. Go to [cirrus-ci.com](https://cirrus-ci.com/) and sign in with GitHub
2. Enable the `android_build_ci` repository

### 2. Configure rclone for Google Drive

On your local machine:

```bash
# Install rclone
curl https://rclone.org/install.sh | sudo bash

# Configure Google Drive remote (name it "gdrive")
rclone config
# Choose: New remote → name: gdrive → Google Drive → follow OAuth flow

# Create the CI folder structure
rclone mkdir gdrive:LineageOS-CI/ccache
rclone mkdir gdrive:LineageOS-CI/builds

# Encode the config for Cirrus CI
base64 -w0 ~/.config/rclone/rclone.conf
```

### 3. Add Secrets in Cirrus CI

Go to **Cirrus CI → Repository Settings → Encrypted Variables** and add:

| Variable | Value |
|----------|-------|
| `RCLONE_CONFIG` | Base64-encoded `rclone.conf` from step 2 |

### 4. Trigger a Build

Push any commit to this repo, or manually trigger via Cirrus CI dashboard.

## Build Times

| Scenario | Estimated Time | Credits Used |
|----------|---------------|-------------|
| First build (no ccache) | ~3-4 hours | ~5-6 |
| Incremental build (with ccache) | ~45-90 min | ~1-2 |
| Monthly budget (50 free credits) | — | ~25-35 builds |

## File Structure

```
.cirrus.yml              # Cirrus CI build pipeline
local_manifests/
  nethunter.xml           # repo local manifest pointing to custom repos
scripts/
  setup-rclone.sh         # Configure rclone with GDrive credentials
```

## Google Drive Structure

```
LineageOS-CI/
├── ccache/
│   └── ccache.tar.zst    # Compressed ccache (~5-8GB)
└── builds/
    └── lineage-22.2-*.zip # ROM builds (~1GB each)
```
