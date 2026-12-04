                                                                     
                                                                  
USE [RentCarDb_V2];
GO
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
GO
BEGIN TRANSACTION;
IF OBJECT_ID(N'dbo.maDangKyNhanVien', N'U') IS NULL
BEGIN
CREATE TABLE dbo.maDangKyNhanVien (
    idMa INT IDENTITY(1,1) NOT NULL,
    maBam VARCHAR(64) NOT NULL,                                                     
    email VARCHAR(100) NOT NULL,                                                               
    hoTen NVARCHAR(100) NOT NULL,                                                            
    idVaiTro INT NOT NULL,                                         
    hetHan DATETIME2(0) NOT NULL,                                     
    ngayDung DATETIME2(0) NULL,                                                     
    idNguoiCap INT NOT NULL,                            
    ngayCap DATETIME2(0) NOT NULL CONSTRAINT DF_maDangKyNhanVien_ngayCap DEFAULT (DATEADD(HOUR,7,SYSUTCDATETIME())),
    thuHoi BIT NOT NULL CONSTRAINT DF_maDangKyNhanVien_thuHoi DEFAULT (0),                                                                     
    CONSTRAINT PK_maDangKyNhanVien PRIMARY KEY CLUSTERED (idMa),
    CONSTRAINT UQ_maDangKyNhanVien_maBam UNIQUE (maBam),
    CONSTRAINT FK_maDangKyNhanVien_vaiTro FOREIGN KEY (idVaiTro) REFERENCES dbo.vaiTro (idVaiTro),
    CONSTRAINT FK_maDangKyNhanVien_nguoiCap FOREIGN KEY (idNguoiCap) REFERENCES dbo.nguoiDung (idNguoiDung),
    CONSTRAINT CK_maDangKyNhanVien_email CHECK (LEN(LTRIM(RTRIM(email))) > 0 AND CHARINDEX('@', email) > 1),
    CONSTRAINT CK_maDangKyNhanVien_hetHan CHECK (hetHan > ngayCap),
    CONSTRAINT CK_maDangKyNhanVien_ngayDung CHECK (ngayDung IS NULL OR ngayDung >= ngayCap)
);
CREATE UNIQUE NONCLUSTERED INDEX UX_maDangKyNhanVien_email_chuaDung ON dbo.maDangKyNhanVien (email) WHERE ngayDung IS NULL AND thuHoi = 0;
CREATE NONCLUSTERED INDEX IX_maDangKyNhanVien_idVaiTro ON dbo.maDangKyNhanVien (idVaiTro);
CREATE NONCLUSTERED INDEX IX_maDangKyNhanVien_idNguoiCap ON dbo.maDangKyNhanVien (idNguoiCap);
END;
COMMIT TRANSACTION;
GO
