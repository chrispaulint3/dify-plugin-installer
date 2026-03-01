# OpenAI API Compatible Plugin

This plugin provides access to models that are OpenAI-compatible, including LLMs, reranking, text embedding, speech-to-text (STT), and text-to-speech(TTS) models. Developers can easily add models by providing configuration parameters such as the model name and API key.

## Table of Contents

- [Overview](#overview)
- [Installation](#installation)
  - [Online Installation](#online-installation)
  - [Offline Installation](#offline-installation)
- [Prerequisites](#prerequisites)
- [Step 1: Start Private PyPI Server](#step-1-start-private-pypi-server)
  - [Option A: Startup Script (Recommended)](#option-a-using-the-startup-script-recommended)
  - [Option B: Docker (Manual)](#option-b-docker-manual)
  - [Option C: Docker Compose](#option-c-docker-compose)
- [Step 2: Configure Dify Environment](#step-2-configure-dify-environment)
- [Step 3: Restart Dify](#step-3-restart-dify)
- [Step 4: Install Plugin](#step-4-install-plugin)
- [Uninstall/Stop Private PyPI Server](#uninstallstop-private-pypi-server)
- [Troubleshooting](#troubleshooting)

## Overview

This plugin extends Dify with support for OpenAI-API-compatible models. When deploying Dify in an offline (air-gapped) environment, you need to set up a private PyPI server to serve the plugin dependencies.

## Prerequisites

- Docker or Docker Compose installed
- Access to the Dify deployment (docker-compose)
- Plugin package: `langgenius-openai_api_compatible_0.0.35.difypkg`
- Extracted plugin directory: `langgenius-openai_api_compatible_0.0.35/`
- Pre-downloaded wheel packages in `./wheels/` directory

## Offline Installation

### Step 1: Start Private PyPI Server

You need a private PyPI server to serve the plugin dependencies. Two options are provided:

#### Option A: Using the Startup Script (Recommended)

A convenient startup script is provided to manage the pypiserver container.

**Usage:**

```bash
./start_pypiserver.sh <command>
```

**Commands:**

| Command | Description |
|---------|-------------|
| `start` | Start pypiserver (default) |
| `stop` | Stop pypiserver |
| `restart` | Restart pypiserver |
| `status` | Show container status |
| `logs` | View container logs |
| `help` | Show help message |

**Examples:**

```bash
# Start pypiserver
./start_pypiserver.sh start

# Check status
./start_pypiserver.sh status

# View logs
./start_pypiserver.sh logs

# Stop pypiserver
./start_pypiserver.sh stop

# Restart pypiserver
./start_pypiserver.sh restart
```

**Default Configuration:**

- Port: `8080`
- Package directory: `./wheels`
- Container name: `pypiserver`

#### Option B: Docker (Manual)
# Stop and remove existing container (if any)
docker stop pypiserver 2>/dev/null
docker rm pypiserver 2>/dev/null

# Start pypiserver container
docker run -d \
  --name pypiserver \
  -p 8080:8080 \
  -v ./wheels:/data/packages \
  pypiserver/pypiserver:latest \
  run -p 8080 /data/packages
```

**Verify the server is running:**

```bash
curl http://localhost:8080
```

#### Option C: Docker Compose

Add the following to your `docker-compose.yml`:

```yaml
services:
  pypiserver:
    image: pypiserver/pypiserver:latest
    container_name: pypiserver
    ports:
      - "8080:8080"
    volumes:
      - ./wheels:/data/packages
    command: run -p 8080 /data/packages
    restart: unless-stopped
```

Then start with:

```bash
docker compose up -d pypiserver
```

---

### Step 2: Configure Dify Environment

Edit the `.env` file in your Dify deployment directory and add the following environment variables:

```bash
# Private PyPI Server Configuration
PIP_INDEX_URL=http://host.docker.internal:8080/simple
PIP_TRUSTED_HOST=host.docker.internal
```

**Configuration Explanation:**

| Variable | Description | Example |
|----------|-------------|---------|
| `PIP_INDEX_URL` | URL of your private PyPI server | `http://host.docker.internal:8080/simple` |
| `PIP_TRUSTED_HOST` | Hostname to trust (bypasses SSL verification for HTTP) | `host.docker.internal` |

**Network Options:**

| Scenario | PIP_INDEX_URL |
|----------|---------------|
| Same machine (Docker) | `http://host.docker.internal:8080/simple` |
| Docker network | `http://pypiserver:8080/simple` |
| Remote server | `http://<server-ip>:8080/simple` |

---

### Step 3: Restart Dify

Restart the Dify containers to apply the environment variable changes:

```bash
# Navigate to your Dify deployment directory
cd /path/to/dify/docker-compose

# Restart Dify services
docker compose restart
```

Or if using docker-compose (older version):

```bash
docker-compose restart
```

---

### Step 4: Install Plugin

1. Log in to Dify as the admin user
2. Navigate to **Settings** > **Plugins** > **Marketplace**
3. Click **Install** and select the plugin package `langgenius-openai_api_compatible_0.0.35`
4. Follow the on-screen instructions to configure the plugin

---

## Uninstall/Stop Private PyPI Server

**Using the startup script (recommended):**

```bash
# Stop pypiserver
./start_pypiserver.sh stop

# Or restart
./start_pypiserver.sh restart
```

**Manual control:**

```bash
# Stop the container
docker stop pypiserver

# Remove the container
docker rm pypiserver

# Stop and remove at once
docker stop pypiserver && docker rm pypiserver
```

---

## Troubleshooting

### Issue: Plugin installation fails with "Could not find a version that satisfies the requirement"

**Cause:** The private PyPI server is not accessible from within Dify containers.

**Solution:**

1. Verify the pypiserver is running:
   ```bash
   curl http://localhost:8080
   ```

2. Check if the container can reach the host:
   ```bash
   docker exec -it <dify-container> curl http://host.docker.internal:8080
   ```

3. Verify all required packages are in the wheels directory:
   ```bash
   ls ./wheels/ | wc -l  # Should show 43 packages
   ```

### Issue: "Connection refused" errors

**Cause:** The PyPI server port is not exposed correctly.

**Solution:** Ensure port 8080 is not blocked by firewall and the port mapping is correct.

### Issue: SSL certificate warnings

**Solution:** Ensure `PIP_TRUSTED_HOST` is set to your PyPI server hostname.

---

## Appendix: Download Dependencies (For Initial Setup)

If you need to download the wheel packages from an online environment first:

```bash
# Download main dependencies (x86_64)
uv run --with pip pip download -r langgenius-openai_api_compatible_0.0.35/requirements.txt -d ./wheels

# Download dev dependencies (pytest, ruff, black, and their dependencies)
# Create requirements-dev.txt first if it doesn't exist
echo -e "black>=25.1.0\npytest>=8.4.1\nruff>=0.12.5\ncolorama\ncffi" > requirements-dev.txt
uv run --with pip pip download -r requirements-dev.txt -d ./wheels

# Or using pip
pip download -r langgenius-openai_api_compatible_0.0.35/requirements.txt -d ./wheels
```

**Why these extra dependencies are needed:**

1. **requirements.txt vs pyproject.toml**:
   - `pyproject.toml` contains only 3 direct dependencies (`dify-plugin`, `openai`, `setuptools`)
   - `requirements.txt` contains all 43 transitive dependencies (generated by `uv pip compile`)

2. **Why some packages are still missing**:
   - `pytest`, `ruff`, `black`: Listed in `pyproject.toml` under `[dependency-groups]` → `dev`, not included in `requirements.txt`
   - `cffi`: Optional/conditional dependency of `gevent` and `pydantic-core` - may be required in specific Python environments
   - `colorama`: Dependency of `pytest`

**Note:** Use `requirements.txt` instead of `pyproject.toml` because:
- `pyproject.toml` contains only 3 direct dependencies
- `requirements.txt` contains all 43 transitive dependencies

### Multi-Architecture Support (x86_64 + arm64)

If your Dify deployment runs on both x86_64 and arm64 (e.g., Apple Silicon, ARM servers), download packages for both architectures into the same `./wheels` directory:

```bash
# Download x86_64 packages (default, already done above)
uv run --with pip pip download -r langgenius-openai_api_compatible_0.0.35/requirements.txt -d ./wheels
uv run --with pip pip download -r requirements-dev.txt -d ./wheels

# Download arm64 versions of all packages
# Use --only-binary=:all: to avoid source package issues
uv run --with pip pip download -r langgenius-openai_api_compatible_0.0.35/requirements.txt --platform manylinux_2_17_aarch64 --abi cp312 --python-version 3.12 --only-binary=:all: -d ./wheels
uv run --with pip pip download -r requirements-dev.txt --platform manylinux_2_17_aarch64 --abi cp312 --python-version 3.12 --only-binary=:all: -d ./wheels
```

**Note:** pypiserver will automatically serve all packages (both x86_64 and arm64) from the same `./wheels` directory. The Dify plugin installation will automatically select the correct architecture based on the running container's platform.

---

## Support

For issues related to this plugin, please refer to the Dify documentation or open an issue in the project repository.
