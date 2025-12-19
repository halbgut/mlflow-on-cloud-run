# Scale-to-zero mlflow Deployment on Google Cloud Run

This is a simple mlflow configuration that can scale to zero. Generating no cost while not in use. It's made for hobby projects and other use-cases with limited traffic.

The setup uses Litestream to persist mlflow's sqlite database to GCS. That's how you get persistent data storage.

## Prerequisites

- Google Cloud Platform Account
- Artifact Registry repository
- Google Cloud Storage bucket
- Service account with access to the given bucket / path

## Installation

1. Clone the repo
2. Copy .env.example to .env
2.1. Configure a GCS URL for the sqlite database (`GCS_BUCKET_URL`)
2.2. Set your artifact path in `IMAGE_REGISTRY`
2.2. Update `ALLOWED_HOSTS` with your region
2.3. Generate new secrets (`MLFLOW_FLASK_SERVER_SECRET_KEY`, `ADMIN_PASSWORD`)
2.4. Set the service account email (`SERVICE_ACCOUNT`)
2.5. Update `REGION` and `PROJECT_ID`
3. Run the `./build.sh` script. It will build the docker container using buildx (automatically on platform=linux/amd64), push the 

## Notes

This isn't suitable for larger deployments as you can only run one-single mlflow instance with this setup. It's not horizontally scalable as its backed by Litestream.
