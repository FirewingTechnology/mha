import logging
from pythonjsonlogger import jsonlogger
import sys
import time
import uuid
import contextvars
from fastapi import Request

request_id_ctx_var = contextvars.ContextVar("request_id", default=None)
correlation_id_ctx_var = contextvars.ContextVar("correlation_id", default=None)
user_id_ctx_var = contextvars.ContextVar("user_id", default=None)

class AppJsonFormatter(jsonlogger.JsonFormatter):
    def add_fields(self, log_record, record, message_dict):
        super(AppJsonFormatter, self).add_fields(log_record, record, message_dict)
        req_id = request_id_ctx_var.get()
        if req_id:
            log_record['request_id'] = req_id
        corr_id = correlation_id_ctx_var.get()
        if corr_id:
            log_record['correlation_id'] = corr_id
        user_id = user_id_ctx_var.get()
        if user_id:
            log_record['user_id'] = user_id

def setup_structured_logging():
    logger = logging.getLogger("mha-backend")
    logger.setLevel(logging.INFO)
    
    if not logger.handlers:
        if hasattr(sys.stdout, 'reconfigure'):
            try:
                sys.stdout.reconfigure(encoding='utf-8')
            except Exception:
                pass
        logHandler = logging.StreamHandler(sys.stdout)
        formatter = AppJsonFormatter(
            '%(timestamp)s %(level)s %(name)s %(message)s',
            timestamp=True
        )
        logHandler.setFormatter(formatter)
        logger.addHandler(logHandler)
    
    return logger

logger = setup_structured_logging()

async def logging_middleware(request: Request, call_next):
    req_id = str(uuid.uuid4())
    request_id_ctx_var.set(req_id)
    
    corr_id = request.headers.get("X-Correlation-ID")
    if corr_id:
        correlation_id_ctx_var.set(corr_id)
        
    start_time = time.time()
    response = None
    try:
        response = await call_next(request)
        return response
    finally:
        process_time_ms = (time.time() - start_time) * 1000
        status_code = response.status_code if response else 500
        
        logger.info(
            "Request processed",
            extra={
                "request_path": request.url.path,
                "method": request.method,
                "status_code": status_code,
                "duration_ms": round(process_time_ms, 2),
                "client_ip": request.client.host if request.client else None
            }
        )

