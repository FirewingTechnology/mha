import os
import aiofiles
from typing import BinaryIO
from fastapi import UploadFile

class StorageBackend:
    async def upload(self, file: UploadFile, destination_path: str) -> str:
        raise NotImplementedError

    async def get_url(self, file_path: str) -> str:
        raise NotImplementedError

class LocalStorage(StorageBackend):
    def __init__(self, base_dir: str = "uploads"):
        self.base_dir = base_dir
        os.makedirs(self.base_dir, exist_ok=True)
        
    async def upload(self, file: UploadFile, destination_path: str) -> str:
        full_path = os.path.join(self.base_dir, destination_path)
        os.makedirs(os.path.dirname(full_path), exist_ok=True)
        
        async with aiofiles.open(full_path, 'wb') as out_file:
            content = await file.read()
            await out_file.write(content)
            
        return full_path

    async def get_url(self, file_path: str) -> str:
        return f"/files/{file_path}"

class S3Storage(StorageBackend):
    def __init__(self, bucket: str, region: str = "us-east-1"):
        self.bucket = bucket
        self.region = region
        # boto3 or aiobotocore client initialization would go here
        
    async def upload(self, file: UploadFile, destination_path: str) -> str:
        # Implementation for S3 / Cloudflare R2
        # s3_client.upload_fileobj(file.file, self.bucket, destination_path)
        return f"s3://{self.bucket}/{destination_path}"

    async def get_url(self, file_path: str) -> str:
        return f"https://{self.bucket}.s3.{self.region}.amazonaws.com/{file_path}"

# Dependency Injection / Factory
def get_storage() -> StorageBackend:
    provider = os.getenv("STORAGE_PROVIDER", "local")
    if provider == "s3":
        return S3Storage(bucket=os.getenv("S3_BUCKET", "mental-health-assets"))
    return LocalStorage()

storage_client = get_storage()
