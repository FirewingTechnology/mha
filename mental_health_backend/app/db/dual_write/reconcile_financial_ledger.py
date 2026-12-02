"""
app/db/dual_write/reconcile_financial_ledger.py — Re-export proxy for ETL reconciliation engine
"""

from app.db.etl.reconcile_financial_ledger import (
    reconcile_financial_data,
    main
)

__all__ = ["reconcile_financial_data", "main"]

if __name__ == "__main__":
    import asyncio
    asyncio.run(main())
