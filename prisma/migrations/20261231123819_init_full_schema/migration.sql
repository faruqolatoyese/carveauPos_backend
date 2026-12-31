-- CreateEnum
CREATE TYPE "StaffRole" AS ENUM ('MANAGER', 'CASHIER', 'STOCK_OFFICER');

-- CreateEnum
CREATE TYPE "PaymentMethod" AS ENUM ('CASH', 'TRANSFER', 'CARD', 'CREDIT');

-- CreateEnum
CREATE TYPE "SaleStatus" AS ENUM ('COMPLETED', 'REFUNDED');

-- CreateEnum
CREATE TYPE "TransferStatus" AS ENUM ('WAITING', 'CONFIRMED');

-- CreateEnum
CREATE TYPE "HeldSaleStatus" AS ENUM ('HELD', 'RESUMED', 'COMPLETED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "DiscountType" AS ENUM ('AMOUNT', 'PERCENT');

-- CreateEnum
CREATE TYPE "StockMovementType" AS ENUM ('OPENING', 'RECEIVED', 'SALE', 'REFUND', 'DAMAGED', 'MISSING', 'EXPIRED', 'COUNT', 'EDIT');

-- CreateEnum
CREATE TYPE "StockCountStatus" AS ENUM ('PENDING', 'APPLIED', 'REJECTED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "ApprovalKind" AS ENUM ('REFUND', 'DISCOUNT', 'STOCK_COUNT');

-- CreateEnum
CREATE TYPE "ApprovalStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "PaperWidth" AS ENUM ('MM58', 'MM80');

-- CreateEnum
CREATE TYPE "LogLevel" AS ENUM ('INFO', 'WARN', 'ERROR');

-- CreateTable
CREATE TABLE "Owner" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "businessName" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "phone" TEXT,
    "passwordHash" TEXT NOT NULL,
    "approvalPinHash" TEXT,
    "failedLoginCount" INTEGER NOT NULL DEFAULT 0,
    "lockedUntil" TIMESTAMPTZ(3),
    "approvalFailedCount" INTEGER NOT NULL DEFAULT 0,
    "approvalLockedUntil" TIMESTAMPTZ(3),
    "lastLoginAt" TIMESTAMPTZ(3),
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "Owner_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Staff" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "staffCode" TEXT NOT NULL,
    "staffCodeKey" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "phone" TEXT,
    "role" "StaffRole" NOT NULL,
    "pinHash" TEXT NOT NULL,
    "mustChangePin" BOOLEAN NOT NULL DEFAULT true,
    "failedLoginCount" INTEGER NOT NULL DEFAULT 0,
    "lockedUntil" TIMESTAMPTZ(3),
    "approvalFailedCount" INTEGER NOT NULL DEFAULT 0,
    "approvalLockedUntil" TIMESTAMPTZ(3),
    "deactivatedAt" TIMESTAMPTZ(3),
    "deactivationReason" TEXT,
    "lastLoginAt" TIMESTAMPTZ(3),
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "Staff_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "StoreMember" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "ownerId" UUID,
    "staffId" UUID,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "StoreMember_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AuthSession" (
    "id" UUID NOT NULL,
    "ownerId" UUID,
    "staffId" UUID,
    "refreshTokenHash" TEXT NOT NULL,
    "previousTokenHash" TEXT,
    "rotatedAt" TIMESTAMPTZ(3),
    "expiresAt" TIMESTAMPTZ(3) NOT NULL,
    "lastUsedAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "revokedAt" TIMESTAMPTZ(3),
    "revokedReason" TEXT,
    "userAgent" TEXT,
    "ipAddress" TEXT,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "AuthSession_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PasswordResetToken" (
    "id" UUID NOT NULL,
    "ownerId" UUID NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "expiresAt" TIMESTAMPTZ(3) NOT NULL,
    "usedAt" TIMESTAMPTZ(3),
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PasswordResetToken_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Store" (
    "id" UUID NOT NULL,
    "ownerId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "address" TEXT,
    "phone" TEXT,
    "closedAt" TIMESTAMPTZ(3),
    "closeReason" TEXT,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "Store_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "StoreSettings" (
    "storeId" UUID NOT NULL,
    "receiptName" TEXT NOT NULL,
    "receiptPhone" TEXT,
    "receiptFooter" TEXT NOT NULL DEFAULT 'Thank you for shopping with us!',
    "defaultLowStock" INTEGER NOT NULL DEFAULT 5,
    "approveDiscount" BOOLEAN NOT NULL DEFAULT true,
    "approveRefund" BOOLEAN NOT NULL DEFAULT true,
    "approveStockCount" BOOLEAN NOT NULL DEFAULT true,
    "paperWidth" "PaperWidth" NOT NULL DEFAULT 'MM80',
    "receiptCopies" INTEGER NOT NULL DEFAULT 1,
    "autoPrint" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "StoreSettings_pkey" PRIMARY KEY ("storeId")
);

-- CreateTable
CREATE TABLE "StoreCounter" (
    "storeId" UUID NOT NULL,
    "lastReceiptNo" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "StoreCounter_pkey" PRIMARY KEY ("storeId")
);

-- CreateTable
CREATE TABLE "Category" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "Category_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Product" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "categoryId" UUID,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "imagePath" TEXT,
    "unit" TEXT NOT NULL,
    "barcode" TEXT,
    "costPrice" DECIMAL(14,2) NOT NULL,
    "sellingPrice" DECIMAL(14,2) NOT NULL,
    "quantity" INTEGER NOT NULL DEFAULT 0,
    "lowStockThreshold" INTEGER NOT NULL,
    "archivedAt" TIMESTAMPTZ(3),
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "Product_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "StockMovement" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "productId" UUID NOT NULL,
    "type" "StockMovementType" NOT NULL,
    "quantityChange" INTEGER NOT NULL,
    "quantityAfter" INTEGER NOT NULL,
    "note" TEXT,
    "unitCostBefore" DECIMAL(14,2),
    "unitCostAfter" DECIMAL(14,2),
    "saleId" UUID,
    "refundId" UUID,
    "stockCountId" UUID,
    "clientRequestId" UUID,
    "createdById" UUID NOT NULL,
    "approvedById" UUID,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "StockMovement_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "StockCount" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "status" "StockCountStatus" NOT NULL,
    "note" TEXT,
    "createdById" UUID NOT NULL,
    "approvedById" UUID,
    "appliedAt" TIMESTAMPTZ(3),
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "StockCount_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "StockCountItem" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "stockCountId" UUID NOT NULL,
    "productId" UUID NOT NULL,
    "systemQuantity" INTEGER NOT NULL,
    "countedQuantity" INTEGER NOT NULL,
    "difference" INTEGER NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "StockCountItem_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Customer" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "phone" TEXT,
    "phoneKey" TEXT,
    "address" TEXT,
    "note" TEXT,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "Customer_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Sale" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "receiptNo" INTEGER NOT NULL,
    "clientRequestId" UUID NOT NULL,
    "status" "SaleStatus" NOT NULL DEFAULT 'COMPLETED',
    "method" "PaymentMethod" NOT NULL,
    "subtotal" DECIMAL(14,2) NOT NULL,
    "discount" DECIMAL(14,2) NOT NULL DEFAULT 0,
    "total" DECIMAL(14,2) NOT NULL,
    "soldById" UUID NOT NULL,
    "discountApprovedById" UUID,
    "customerId" UUID,
    "amountReceived" DECIMAL(14,2),
    "changeGiven" DECIMAL(14,2),
    "paymentReference" TEXT,
    "transferStatus" "TransferStatus",
    "transferConfirmedById" UUID,
    "transferConfirmedAt" TIMESTAMPTZ(3),
    "dueDate" DATE,
    "depositAmount" DECIMAL(14,2),
    "creditAmount" DECIMAL(14,2),
    "creditOutstanding" DECIMAL(14,2) NOT NULL DEFAULT 0,
    "printCount" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "Sale_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SaleItem" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "saleId" UUID NOT NULL,
    "productId" UUID NOT NULL,
    "productName" TEXT NOT NULL,
    "unit" TEXT NOT NULL,
    "barcode" TEXT,
    "quantity" INTEGER NOT NULL,
    "unitPrice" DECIMAL(14,2) NOT NULL,
    "unitCost" DECIMAL(14,2) NOT NULL,
    "lineTotal" DECIMAL(14,2) NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "SaleItem_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Refund" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "saleId" UUID NOT NULL,
    "amount" DECIMAL(14,2) NOT NULL,
    "amountReturned" DECIMAL(14,2) NOT NULL,
    "reason" TEXT NOT NULL,
    "refundedById" UUID NOT NULL,
    "approvedById" UUID,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Refund_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "HeldSale" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "status" "HeldSaleStatus" NOT NULL DEFAULT 'HELD',
    "heldById" UUID NOT NULL,
    "customerId" UUID,
    "discountType" "DiscountType" NOT NULL DEFAULT 'AMOUNT',
    "discountValue" DECIMAL(14,2) NOT NULL DEFAULT 0,
    "method" "PaymentMethod" NOT NULL,
    "paymentReference" TEXT,
    "dueDate" DATE,
    "depositAmount" DECIMAL(14,2),
    "totalEstimate" DECIMAL(14,2) NOT NULL,
    "cancelReason" TEXT,
    "saleId" UUID,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "HeldSale_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "HeldSaleItem" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "heldSaleId" UUID NOT NULL,
    "productId" UUID NOT NULL,
    "quantity" INTEGER NOT NULL,
    "unitPrice" DECIMAL(14,2) NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "HeldSaleItem_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Repayment" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "customerId" UUID NOT NULL,
    "clientRequestId" UUID NOT NULL,
    "amount" DECIMAL(14,2) NOT NULL,
    "method" "PaymentMethod" NOT NULL,
    "receivedById" UUID NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Repayment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RepaymentAllocation" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "repaymentId" UUID NOT NULL,
    "saleId" UUID NOT NULL,
    "amount" DECIMAL(14,2) NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "RepaymentAllocation_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Expense" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "amount" DECIMAL(14,2) NOT NULL,
    "expenseDate" DATE NOT NULL,
    "category" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "recordedById" UUID NOT NULL,
    "receiptPath" TEXT,
    "receiptMimeType" TEXT,
    "receiptSizeBytes" INTEGER,
    "receiptUploadedAt" TIMESTAMPTZ(3),
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "Expense_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ExpenseRevision" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "expenseId" UUID NOT NULL,
    "editedById" UUID NOT NULL,
    "changes" JSONB NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ExpenseRevision_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ApprovalRequest" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "kind" "ApprovalKind" NOT NULL,
    "status" "ApprovalStatus" NOT NULL DEFAULT 'PENDING',
    "title" TEXT NOT NULL,
    "reason" TEXT NOT NULL,
    "amount" DECIMAL(14,2),
    "saleId" UUID,
    "heldSaleId" UUID,
    "stockCountId" UUID,
    "requestedById" UUID NOT NULL,
    "decidedById" UUID,
    "decidedAt" TIMESTAMPTZ(3),
    "decisionNote" TEXT,
    "requesterSeenAt" TIMESTAMPTZ(3),
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "ApprovalRequest_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ActivityLog" (
    "id" UUID NOT NULL,
    "storeId" UUID NOT NULL,
    "actorId" UUID NOT NULL,
    "action" TEXT NOT NULL,
    "detail" TEXT NOT NULL,
    "reason" TEXT,
    "approvedById" UUID,
    "entityType" TEXT,
    "entityId" UUID,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ActivityLog_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AuditChain" (
    "id" UUID NOT NULL,
    "ownerId" UUID NOT NULL,
    "storeId" UUID,
    "lastSequence" INTEGER NOT NULL DEFAULT 0,
    "lastHash" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "AuditChain_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AuditLog" (
    "id" UUID NOT NULL,
    "chainId" UUID NOT NULL,
    "sequence" INTEGER NOT NULL,
    "storeId" UUID,
    "actorOwnerId" UUID,
    "actorStaffId" UUID,
    "actorName" TEXT NOT NULL,
    "entityType" TEXT NOT NULL,
    "entityId" UUID,
    "entityLabel" TEXT NOT NULL,
    "action" TEXT NOT NULL,
    "changes" JSONB NOT NULL,
    "trigger" TEXT NOT NULL,
    "previousHash" TEXT NOT NULL,
    "hash" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "AuditLog_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SystemLog" (
    "id" UUID NOT NULL,
    "ownerId" UUID,
    "storeId" UUID,
    "staffId" UUID,
    "level" "LogLevel" NOT NULL,
    "event" TEXT NOT NULL,
    "detail" TEXT NOT NULL,
    "device" TEXT,
    "requestId" TEXT,
    "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "SystemLog_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Owner_email_key" ON "Owner"("email");

-- CreateIndex
CREATE UNIQUE INDEX "Staff_staffCode_key" ON "Staff"("staffCode");

-- CreateIndex
CREATE UNIQUE INDEX "Staff_staffCodeKey_key" ON "Staff"("staffCodeKey");

-- CreateIndex
CREATE INDEX "Staff_storeId_deactivatedAt_idx" ON "Staff"("storeId", "deactivatedAt");

-- CreateIndex
CREATE UNIQUE INDEX "Staff_id_storeId_key" ON "Staff"("id", "storeId");

-- CreateIndex
CREATE UNIQUE INDEX "StoreMember_id_storeId_key" ON "StoreMember"("id", "storeId");

-- CreateIndex
CREATE UNIQUE INDEX "StoreMember_storeId_ownerId_key" ON "StoreMember"("storeId", "ownerId");

-- CreateIndex
CREATE UNIQUE INDEX "StoreMember_staffId_storeId_key" ON "StoreMember"("staffId", "storeId");

-- CreateIndex
CREATE UNIQUE INDEX "AuthSession_refreshTokenHash_key" ON "AuthSession"("refreshTokenHash");

-- CreateIndex
CREATE INDEX "AuthSession_ownerId_idx" ON "AuthSession"("ownerId");

-- CreateIndex
CREATE INDEX "AuthSession_staffId_idx" ON "AuthSession"("staffId");

-- CreateIndex
CREATE INDEX "AuthSession_expiresAt_idx" ON "AuthSession"("expiresAt");

-- CreateIndex
CREATE UNIQUE INDEX "PasswordResetToken_tokenHash_key" ON "PasswordResetToken"("tokenHash");

-- CreateIndex
CREATE INDEX "PasswordResetToken_ownerId_idx" ON "PasswordResetToken"("ownerId");

-- CreateIndex
CREATE INDEX "Store_ownerId_closedAt_idx" ON "Store"("ownerId", "closedAt");

-- CreateIndex
CREATE UNIQUE INDEX "Store_id_ownerId_key" ON "Store"("id", "ownerId");

-- CreateIndex
CREATE UNIQUE INDEX "Category_id_storeId_key" ON "Category"("id", "storeId");

-- CreateIndex
CREATE INDEX "Product_storeId_archivedAt_name_idx" ON "Product"("storeId", "archivedAt", "name");

-- CreateIndex
CREATE INDEX "Product_storeId_categoryId_idx" ON "Product"("storeId", "categoryId");

-- CreateIndex
CREATE UNIQUE INDEX "Product_id_storeId_key" ON "Product"("id", "storeId");

-- CreateIndex
CREATE INDEX "StockMovement_storeId_createdAt_idx" ON "StockMovement"("storeId", "createdAt");

-- CreateIndex
CREATE INDEX "StockMovement_productId_createdAt_idx" ON "StockMovement"("productId", "createdAt");

-- CreateIndex
CREATE INDEX "StockMovement_storeId_type_createdAt_idx" ON "StockMovement"("storeId", "type", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "StockMovement_storeId_clientRequestId_key" ON "StockMovement"("storeId", "clientRequestId");

-- CreateIndex
CREATE INDEX "StockCount_storeId_createdAt_idx" ON "StockCount"("storeId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "StockCount_id_storeId_key" ON "StockCount"("id", "storeId");

-- CreateIndex
CREATE UNIQUE INDEX "StockCountItem_stockCountId_productId_key" ON "StockCountItem"("stockCountId", "productId");

-- CreateIndex
CREATE INDEX "Customer_storeId_name_idx" ON "Customer"("storeId", "name");

-- CreateIndex
CREATE UNIQUE INDEX "Customer_id_storeId_key" ON "Customer"("id", "storeId");

-- CreateIndex
CREATE UNIQUE INDEX "Customer_storeId_phoneKey_key" ON "Customer"("storeId", "phoneKey");

-- CreateIndex
CREATE INDEX "Sale_storeId_createdAt_idx" ON "Sale"("storeId", "createdAt");

-- CreateIndex
CREATE INDEX "Sale_storeId_soldById_createdAt_idx" ON "Sale"("storeId", "soldById", "createdAt");

-- CreateIndex
CREATE INDEX "Sale_storeId_customerId_dueDate_idx" ON "Sale"("storeId", "customerId", "dueDate");

-- CreateIndex
CREATE INDEX "Sale_storeId_transferStatus_idx" ON "Sale"("storeId", "transferStatus");

-- CreateIndex
CREATE UNIQUE INDEX "Sale_id_storeId_key" ON "Sale"("id", "storeId");

-- CreateIndex
CREATE UNIQUE INDEX "Sale_storeId_receiptNo_key" ON "Sale"("storeId", "receiptNo");

-- CreateIndex
CREATE UNIQUE INDEX "Sale_storeId_clientRequestId_key" ON "Sale"("storeId", "clientRequestId");

-- CreateIndex
CREATE INDEX "SaleItem_storeId_productId_idx" ON "SaleItem"("storeId", "productId");

-- CreateIndex
CREATE UNIQUE INDEX "SaleItem_saleId_productId_key" ON "SaleItem"("saleId", "productId");

-- CreateIndex
CREATE INDEX "Refund_storeId_createdAt_idx" ON "Refund"("storeId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "Refund_id_storeId_key" ON "Refund"("id", "storeId");

-- CreateIndex
CREATE UNIQUE INDEX "Refund_saleId_storeId_key" ON "Refund"("saleId", "storeId");

-- CreateIndex
CREATE INDEX "HeldSale_storeId_status_createdAt_idx" ON "HeldSale"("storeId", "status", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "HeldSale_id_storeId_key" ON "HeldSale"("id", "storeId");

-- CreateIndex
CREATE UNIQUE INDEX "HeldSale_saleId_storeId_key" ON "HeldSale"("saleId", "storeId");

-- CreateIndex
CREATE UNIQUE INDEX "HeldSaleItem_heldSaleId_productId_key" ON "HeldSaleItem"("heldSaleId", "productId");

-- CreateIndex
CREATE INDEX "Repayment_storeId_customerId_createdAt_idx" ON "Repayment"("storeId", "customerId", "createdAt");

-- CreateIndex
CREATE INDEX "Repayment_storeId_createdAt_idx" ON "Repayment"("storeId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "Repayment_id_storeId_key" ON "Repayment"("id", "storeId");

-- CreateIndex
CREATE UNIQUE INDEX "Repayment_storeId_clientRequestId_key" ON "Repayment"("storeId", "clientRequestId");

-- CreateIndex
CREATE INDEX "RepaymentAllocation_saleId_idx" ON "RepaymentAllocation"("saleId");

-- CreateIndex
CREATE UNIQUE INDEX "RepaymentAllocation_repaymentId_saleId_key" ON "RepaymentAllocation"("repaymentId", "saleId");

-- CreateIndex
CREATE INDEX "Expense_storeId_expenseDate_idx" ON "Expense"("storeId", "expenseDate");

-- CreateIndex
CREATE UNIQUE INDEX "Expense_id_storeId_key" ON "Expense"("id", "storeId");

-- CreateIndex
CREATE INDEX "ExpenseRevision_expenseId_createdAt_idx" ON "ExpenseRevision"("expenseId", "createdAt");

-- CreateIndex
CREATE INDEX "ApprovalRequest_storeId_status_createdAt_idx" ON "ApprovalRequest"("storeId", "status", "createdAt");

-- CreateIndex
CREATE INDEX "ApprovalRequest_storeId_requestedById_createdAt_idx" ON "ApprovalRequest"("storeId", "requestedById", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "ApprovalRequest_stockCountId_storeId_key" ON "ApprovalRequest"("stockCountId", "storeId");

-- CreateIndex
CREATE INDEX "ActivityLog_storeId_createdAt_idx" ON "ActivityLog"("storeId", "createdAt");

-- CreateIndex
CREATE INDEX "ActivityLog_storeId_actorId_createdAt_idx" ON "ActivityLog"("storeId", "actorId", "createdAt");

-- CreateIndex
CREATE INDEX "ActivityLog_storeId_action_createdAt_idx" ON "ActivityLog"("storeId", "action", "createdAt");

-- CreateIndex
CREATE INDEX "AuditChain_ownerId_idx" ON "AuditChain"("ownerId");

-- CreateIndex
CREATE UNIQUE INDEX "AuditChain_storeId_ownerId_key" ON "AuditChain"("storeId", "ownerId");

-- CreateIndex
CREATE INDEX "AuditLog_storeId_createdAt_idx" ON "AuditLog"("storeId", "createdAt");

-- CreateIndex
CREATE INDEX "AuditLog_storeId_entityType_createdAt_idx" ON "AuditLog"("storeId", "entityType", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "AuditLog_chainId_sequence_key" ON "AuditLog"("chainId", "sequence");

-- CreateIndex
CREATE INDEX "SystemLog_storeId_createdAt_idx" ON "SystemLog"("storeId", "createdAt");

-- CreateIndex
CREATE INDEX "SystemLog_ownerId_createdAt_idx" ON "SystemLog"("ownerId", "createdAt");

-- CreateIndex
CREATE INDEX "SystemLog_createdAt_idx" ON "SystemLog"("createdAt");

-- AddForeignKey
ALTER TABLE "Staff" ADD CONSTRAINT "Staff_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StoreMember" ADD CONSTRAINT "StoreMember_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StoreMember" ADD CONSTRAINT "StoreMember_ownerId_fkey" FOREIGN KEY ("ownerId") REFERENCES "Owner"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StoreMember" ADD CONSTRAINT "StoreMember_storeId_ownerId_fkey" FOREIGN KEY ("storeId", "ownerId") REFERENCES "Store"("id", "ownerId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StoreMember" ADD CONSTRAINT "StoreMember_staffId_storeId_fkey" FOREIGN KEY ("staffId", "storeId") REFERENCES "Staff"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuthSession" ADD CONSTRAINT "AuthSession_ownerId_fkey" FOREIGN KEY ("ownerId") REFERENCES "Owner"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuthSession" ADD CONSTRAINT "AuthSession_staffId_fkey" FOREIGN KEY ("staffId") REFERENCES "Staff"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PasswordResetToken" ADD CONSTRAINT "PasswordResetToken_ownerId_fkey" FOREIGN KEY ("ownerId") REFERENCES "Owner"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Store" ADD CONSTRAINT "Store_ownerId_fkey" FOREIGN KEY ("ownerId") REFERENCES "Owner"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StoreSettings" ADD CONSTRAINT "StoreSettings_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StoreCounter" ADD CONSTRAINT "StoreCounter_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Category" ADD CONSTRAINT "Category_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Product" ADD CONSTRAINT "Product_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Product" ADD CONSTRAINT "Product_categoryId_storeId_fkey" FOREIGN KEY ("categoryId", "storeId") REFERENCES "Category"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_productId_storeId_fkey" FOREIGN KEY ("productId", "storeId") REFERENCES "Product"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_saleId_storeId_fkey" FOREIGN KEY ("saleId", "storeId") REFERENCES "Sale"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_refundId_storeId_fkey" FOREIGN KEY ("refundId", "storeId") REFERENCES "Refund"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_stockCountId_storeId_fkey" FOREIGN KEY ("stockCountId", "storeId") REFERENCES "StockCount"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_createdById_storeId_fkey" FOREIGN KEY ("createdById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_approvedById_storeId_fkey" FOREIGN KEY ("approvedById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StockCount" ADD CONSTRAINT "StockCount_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StockCount" ADD CONSTRAINT "StockCount_createdById_storeId_fkey" FOREIGN KEY ("createdById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StockCount" ADD CONSTRAINT "StockCount_approvedById_storeId_fkey" FOREIGN KEY ("approvedById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StockCountItem" ADD CONSTRAINT "StockCountItem_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StockCountItem" ADD CONSTRAINT "StockCountItem_stockCountId_storeId_fkey" FOREIGN KEY ("stockCountId", "storeId") REFERENCES "StockCount"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StockCountItem" ADD CONSTRAINT "StockCountItem_productId_storeId_fkey" FOREIGN KEY ("productId", "storeId") REFERENCES "Product"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Customer" ADD CONSTRAINT "Customer_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Sale" ADD CONSTRAINT "Sale_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Sale" ADD CONSTRAINT "Sale_soldById_storeId_fkey" FOREIGN KEY ("soldById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Sale" ADD CONSTRAINT "Sale_discountApprovedById_storeId_fkey" FOREIGN KEY ("discountApprovedById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Sale" ADD CONSTRAINT "Sale_transferConfirmedById_storeId_fkey" FOREIGN KEY ("transferConfirmedById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Sale" ADD CONSTRAINT "Sale_customerId_storeId_fkey" FOREIGN KEY ("customerId", "storeId") REFERENCES "Customer"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SaleItem" ADD CONSTRAINT "SaleItem_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SaleItem" ADD CONSTRAINT "SaleItem_saleId_storeId_fkey" FOREIGN KEY ("saleId", "storeId") REFERENCES "Sale"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SaleItem" ADD CONSTRAINT "SaleItem_productId_storeId_fkey" FOREIGN KEY ("productId", "storeId") REFERENCES "Product"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Refund" ADD CONSTRAINT "Refund_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Refund" ADD CONSTRAINT "Refund_saleId_storeId_fkey" FOREIGN KEY ("saleId", "storeId") REFERENCES "Sale"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Refund" ADD CONSTRAINT "Refund_refundedById_storeId_fkey" FOREIGN KEY ("refundedById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Refund" ADD CONSTRAINT "Refund_approvedById_storeId_fkey" FOREIGN KEY ("approvedById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HeldSale" ADD CONSTRAINT "HeldSale_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HeldSale" ADD CONSTRAINT "HeldSale_heldById_storeId_fkey" FOREIGN KEY ("heldById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HeldSale" ADD CONSTRAINT "HeldSale_customerId_storeId_fkey" FOREIGN KEY ("customerId", "storeId") REFERENCES "Customer"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HeldSale" ADD CONSTRAINT "HeldSale_saleId_storeId_fkey" FOREIGN KEY ("saleId", "storeId") REFERENCES "Sale"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HeldSaleItem" ADD CONSTRAINT "HeldSaleItem_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HeldSaleItem" ADD CONSTRAINT "HeldSaleItem_heldSaleId_storeId_fkey" FOREIGN KEY ("heldSaleId", "storeId") REFERENCES "HeldSale"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HeldSaleItem" ADD CONSTRAINT "HeldSaleItem_productId_storeId_fkey" FOREIGN KEY ("productId", "storeId") REFERENCES "Product"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Repayment" ADD CONSTRAINT "Repayment_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Repayment" ADD CONSTRAINT "Repayment_customerId_storeId_fkey" FOREIGN KEY ("customerId", "storeId") REFERENCES "Customer"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Repayment" ADD CONSTRAINT "Repayment_receivedById_storeId_fkey" FOREIGN KEY ("receivedById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RepaymentAllocation" ADD CONSTRAINT "RepaymentAllocation_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RepaymentAllocation" ADD CONSTRAINT "RepaymentAllocation_repaymentId_storeId_fkey" FOREIGN KEY ("repaymentId", "storeId") REFERENCES "Repayment"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RepaymentAllocation" ADD CONSTRAINT "RepaymentAllocation_saleId_storeId_fkey" FOREIGN KEY ("saleId", "storeId") REFERENCES "Sale"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Expense" ADD CONSTRAINT "Expense_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Expense" ADD CONSTRAINT "Expense_recordedById_storeId_fkey" FOREIGN KEY ("recordedById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ExpenseRevision" ADD CONSTRAINT "ExpenseRevision_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ExpenseRevision" ADD CONSTRAINT "ExpenseRevision_expenseId_storeId_fkey" FOREIGN KEY ("expenseId", "storeId") REFERENCES "Expense"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ExpenseRevision" ADD CONSTRAINT "ExpenseRevision_editedById_storeId_fkey" FOREIGN KEY ("editedById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ApprovalRequest" ADD CONSTRAINT "ApprovalRequest_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ApprovalRequest" ADD CONSTRAINT "ApprovalRequest_saleId_storeId_fkey" FOREIGN KEY ("saleId", "storeId") REFERENCES "Sale"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ApprovalRequest" ADD CONSTRAINT "ApprovalRequest_heldSaleId_storeId_fkey" FOREIGN KEY ("heldSaleId", "storeId") REFERENCES "HeldSale"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ApprovalRequest" ADD CONSTRAINT "ApprovalRequest_stockCountId_storeId_fkey" FOREIGN KEY ("stockCountId", "storeId") REFERENCES "StockCount"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ApprovalRequest" ADD CONSTRAINT "ApprovalRequest_requestedById_storeId_fkey" FOREIGN KEY ("requestedById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ApprovalRequest" ADD CONSTRAINT "ApprovalRequest_decidedById_storeId_fkey" FOREIGN KEY ("decidedById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ActivityLog" ADD CONSTRAINT "ActivityLog_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ActivityLog" ADD CONSTRAINT "ActivityLog_actorId_storeId_fkey" FOREIGN KEY ("actorId", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ActivityLog" ADD CONSTRAINT "ActivityLog_approvedById_storeId_fkey" FOREIGN KEY ("approvedById", "storeId") REFERENCES "StoreMember"("id", "storeId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditChain" ADD CONSTRAINT "AuditChain_ownerId_fkey" FOREIGN KEY ("ownerId") REFERENCES "Owner"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditChain" ADD CONSTRAINT "AuditChain_storeId_ownerId_fkey" FOREIGN KEY ("storeId", "ownerId") REFERENCES "Store"("id", "ownerId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditLog" ADD CONSTRAINT "AuditLog_chainId_fkey" FOREIGN KEY ("chainId") REFERENCES "AuditChain"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditLog" ADD CONSTRAINT "AuditLog_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditLog" ADD CONSTRAINT "AuditLog_actorOwnerId_fkey" FOREIGN KEY ("actorOwnerId") REFERENCES "Owner"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditLog" ADD CONSTRAINT "AuditLog_actorStaffId_fkey" FOREIGN KEY ("actorStaffId") REFERENCES "Staff"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SystemLog" ADD CONSTRAINT "SystemLog_ownerId_fkey" FOREIGN KEY ("ownerId") REFERENCES "Owner"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SystemLog" ADD CONSTRAINT "SystemLog_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES "Store"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SystemLog" ADD CONSTRAINT "SystemLog_staffId_fkey" FOREIGN KEY ("staffId") REFERENCES "Staff"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- ==========================================================
-- Extra rules, written by hand because Prisma cannot express them
-- ==========================================================

-- 1. Values that must always be true

ALTER TABLE "StoreMember" ADD CONSTRAINT "StoreMember_one_identity_check" CHECK (
  num_nonnulls("ownerId", "staffId") = 1
);
ALTER TABLE "AuthSession" ADD CONSTRAINT "AuthSession_one_identity_check" CHECK (
  num_nonnulls("ownerId", "staffId") = 1
);
ALTER TABLE "StoreSettings" ADD CONSTRAINT "StoreSettings_values_check" CHECK (
  "defaultLowStock" >= 0 AND "receiptCopies" BETWEEN 1 AND 3
);
ALTER TABLE "StoreCounter" ADD CONSTRAINT "StoreCounter_receipt_no_check" CHECK (
  "lastReceiptNo" >= 0
);
ALTER TABLE "Product" ADD CONSTRAINT "Product_prices_check" CHECK (
  "costPrice" >= 0 AND "sellingPrice" >= 0
);
ALTER TABLE "Product" ADD CONSTRAINT "Product_stock_check" CHECK (
  "quantity" >= 0 AND "lowStockThreshold" >= 0
);
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_after_check" CHECK (
  "quantityAfter" >= 0
);
ALTER TABLE "StockMovement" ADD CONSTRAINT "StockMovement_direction_check" CHECK (
  CASE
    WHEN "type" IN ('OPENING', 'RECEIVED', 'REFUND') THEN "quantityChange" > 0
    WHEN "type" IN ('SALE', 'DAMAGED', 'MISSING', 'EXPIRED') THEN "quantityChange" < 0
    ELSE "quantityChange" <> 0
  END
);
ALTER TABLE "StockCountItem" ADD CONSTRAINT "StockCountItem_difference_check" CHECK (
  "countedQuantity" >= 0 AND "difference" = "countedQuantity" - "systemQuantity"
);
ALTER TABLE "Sale" ADD CONSTRAINT "Sale_totals_check" CHECK (
  "discount" >= 0 AND "discount" <= "subtotal" AND "total" = "subtotal" - "discount"
);
ALTER TABLE "Sale" ADD CONSTRAINT "Sale_credit_check" CHECK (
  CASE WHEN "method" = 'CREDIT' THEN
    num_nulls("customerId", "dueDate", "depositAmount", "creditAmount") = 0
    AND "depositAmount" >= 0 AND "creditAmount" > 0 AND "depositAmount" + "creditAmount" = "total"
    AND "creditOutstanding" BETWEEN 0 AND "creditAmount"
  ELSE num_nonnulls("dueDate", "depositAmount", "creditAmount") = 0 AND "creditOutstanding" = 0 END
);
ALTER TABLE "Sale" ADD CONSTRAINT "Sale_transfer_check" CHECK (
  ("method" = 'TRANSFER') = ("transferStatus" IS NOT NULL)
);
ALTER TABLE "SaleItem" ADD CONSTRAINT "SaleItem_amounts_check" CHECK (
  "quantity" > 0 AND "unitPrice" >= 0 AND "unitCost" >= 0 AND "lineTotal" = "quantity" * "unitPrice"
);
ALTER TABLE "Refund" ADD CONSTRAINT "Refund_amounts_check" CHECK (
  "amountReturned" >= 0 AND "amountReturned" <= "amount"
);
ALTER TABLE "HeldSaleItem" ADD CONSTRAINT "HeldSaleItem_amounts_check" CHECK (
  "quantity" > 0 AND "unitPrice" >= 0
);
ALTER TABLE "Repayment" ADD CONSTRAINT "Repayment_amount_check" CHECK (
  "amount" > 0 AND "method" <> 'CREDIT'
);
ALTER TABLE "RepaymentAllocation" ADD CONSTRAINT "RepaymentAllocation_amount_check" CHECK (
  "amount" > 0
);
ALTER TABLE "Expense" ADD CONSTRAINT "Expense_amount_check" CHECK (
  "amount" > 0
);
ALTER TABLE "ApprovalRequest" ADD CONSTRAINT "ApprovalRequest_subject_check" CHECK (
  num_nonnulls("saleId", "heldSaleId", "stockCountId") = 1 AND CASE "kind"
    WHEN 'REFUND' THEN "saleId" IS NOT NULL
    WHEN 'DISCOUNT' THEN "heldSaleId" IS NOT NULL
    WHEN 'STOCK_COUNT' THEN "stockCountId" IS NOT NULL
  END
);

-- 2. Unique only in some cases

-- "Snacks" and "snacks" are the same category.
CREATE UNIQUE INDEX "Category_storeId_name_ci_key" ON "Category" ("storeId", lower("name"));
-- An archived product releases its barcode.
CREATE UNIQUE INDEX "Product_storeId_barcode_active_key" ON "Product" ("storeId", "barcode") WHERE "archivedAt" IS NULL;
-- One refund request waiting per receipt.
CREATE UNIQUE INDEX "ApprovalRequest_pending_refund_key" ON "ApprovalRequest" ("saleId") WHERE "kind" = 'REFUND' AND "status" = 'PENDING';
-- One account-level audit chain per owner.
CREATE UNIQUE INDEX "AuditChain_owner_level_key" ON "AuditChain" ("ownerId") WHERE "storeId" IS NULL;

-- 3. History that cannot be changed or deleted

CREATE FUNCTION "refuse_change"() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION '% is append-only', TG_TABLE_NAME;
END;
$$;

CREATE TRIGGER "StockMovement_append_only" BEFORE UPDATE OR DELETE ON "StockMovement" FOR EACH ROW EXECUTE FUNCTION "refuse_change"();
CREATE TRIGGER "SaleItem_append_only" BEFORE UPDATE OR DELETE ON "SaleItem" FOR EACH ROW EXECUTE FUNCTION "refuse_change"();
CREATE TRIGGER "Repayment_append_only" BEFORE UPDATE OR DELETE ON "Repayment" FOR EACH ROW EXECUTE FUNCTION "refuse_change"();
CREATE TRIGGER "RepaymentAllocation_append_only" BEFORE UPDATE OR DELETE ON "RepaymentAllocation" FOR EACH ROW EXECUTE FUNCTION "refuse_change"();
CREATE TRIGGER "ExpenseRevision_append_only" BEFORE UPDATE OR DELETE ON "ExpenseRevision" FOR EACH ROW EXECUTE FUNCTION "refuse_change"();
CREATE TRIGGER "ActivityLog_append_only" BEFORE UPDATE OR DELETE ON "ActivityLog" FOR EACH ROW EXECUTE FUNCTION "refuse_change"();
CREATE TRIGGER "AuditLog_append_only" BEFORE UPDATE OR DELETE ON "AuditLog" FOR EACH ROW EXECUTE FUNCTION "refuse_change"();
