# ForestDB

A highly configurable PostgreSQL Docker setup with dynamic configuration, volume mounting, and automated database/user provisioning.

---

## 🛠️ Prerequisites & Setup

Before starting the container for the first time, you **must set the master password**:

1. Open or create the `pg_master_password` file in the root directory.
2. Replace its content with your desired master user password.

---

## ⚙️ Overriding Default Settings

You can override default configuration values by creating plain-text configuration files in the project root directory:

| Config File | Description | Default Value |
| :--- | :--- | :--- |
| `host.port` | Host port to bind to PostgreSQL (`5432`) | `5050` |
| `image.name` | Docker image tag name | `forestdb` |
| `container.name` | Running Docker container name | `forestdb` |
| `network.name` | Target Docker network name | `forestnetwork` |
| `storage.dir` | Host directory to bind-mount to `/var/lib/postgresql` | *None (Ephemeral)* |
| `VERSION` | Image version tag | `0.1.0` |

---

## 🚀 Building & Running

### Option 1: Using Shell Scripts
Build and launch the container using the provided wrapper scripts:

```bash
# Build the Docker image
./build.sh

# Run the Docker container
./run.sh