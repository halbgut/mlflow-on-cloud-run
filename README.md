# Scale-to-zero mlflow Deployment on Google Cloud Run

This is a simple mlflow configuration that can scale to zero. Generating no cost while not in use. It's made for hobby projects and other use-cases with limited traffic.

The setup uses Litestream to persist mlflow's sqlite database to GCS. That's how you get persistent data storage.

## Prerequisites

- Google Cloud Platform Account
- Artifact Registry repository
- Google Cloud Storage bucket
- Service account with access to the given bucket / path

## Installation

- Clone the repo
- Copy .env.example to .env
    - Configure a GCS URL for the sqlite database (`GCS_BUCKET_URL`)
    - Set your artifact path in `IMAGE_REGISTRY`
    - Update `ALLOWED_HOSTS` with your region
    - Generate new secrets (`MLFLOW_FLASK_SERVER_SECRET_KEY`, `ADMIN_PASSWORD`)
    - Set the service account email (`SERVICE_ACCOUNT`)
    - Update `REGION` and `PROJECT_ID`
- Run the `./build.sh` script. It will build the docker container using buildx (automatically on platform=linux/amd64), push it and the create or update your cloud run service.

## Notes

This isn't suitable for larger deployments as you can only run one-single mlflow instance with this setup. It's not horizontally scalable as its backed by Litestream.
