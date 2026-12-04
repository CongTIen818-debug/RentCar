                                                                                        
                                                              
                                                                                                                        
                                                                                             
           
                                                                                                             
                                                                 
                                                                                
                                                                    
                                                                               
                                                                                             
                                                                                              
                                                                                           

USE master;
GO
IF DB_ID(N'RentCarDb') IS NOT NULL
BEGIN
    ALTER DATABASE [RentCarDb] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [RentCarDb];
END
GO
CREATE DATABASE [RentCarDb];
GO
USE [RentCarDb];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

                                                                            

                                                                                                              
CREATE TABLE dbo.vaiTro (
    idVaiTro INT IDENTITY(1,1) NOT NULL,
    tenVaiTro NVARCHAR(50) NOT NULL,
    maVaiTro VARCHAR(20) NOT NULL,
    CONSTRAINT PK_vaiTro PRIMARY KEY CLUSTERED (idVaiTro),
    CONSTRAINT UQ_vaiTro_maVaiTro UNIQUE (maVaiTro),
    CONSTRAINT CK_vaiTro_tenVaiTro CHECK (LEN(LTRIM(RTRIM(tenVaiTro))) > 0)
);
GO

                                                                                                                                        
CREATE TABLE dbo.nguoiDung (
    idNguoiDung INT IDENTITY(1,1) NOT NULL,
    hoTen NVARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,                        
    matKhau VARCHAR(512) NOT NULL,                                                                     
    ngaySinh DATE NULL,                                       
    soDienThoai VARCHAR(20) NULL,
    cccd VARCHAR(20) NULL,                                                                       
    diaChi NVARCHAR(255) NULL,
    trangThai BIT NOT NULL CONSTRAINT DF_nguoiDung_trangThai DEFAULT (1),                                                           
    soLanSai INT NOT NULL CONSTRAINT DF_nguoiDung_soLanSai DEFAULT (0),                                                       
    khoaDen DATETIME2(0) NULL,                                                      
    maDatLaiMatKhau VARCHAR(512) NULL,                                       
    hanMaDatLai DATETIME2(0) NULL,                                                 
    idVaiTro INT NOT NULL,
    CONSTRAINT PK_nguoiDung PRIMARY KEY CLUSTERED (idNguoiDung),
    CONSTRAINT UQ_nguoiDung_email UNIQUE (email),
    CONSTRAINT FK_nguoiDung_vaiTro FOREIGN KEY (idVaiTro) REFERENCES dbo.vaiTro (idVaiTro),
    CONSTRAINT CK_nguoiDung_email CHECK (LEN(LTRIM(RTRIM(email))) > 0),
    CONSTRAINT CK_nguoiDung_soLanSai CHECK (soLanSai >= 0)
);
GO

                                                                                                                               
CREATE TABLE dbo.giayPhepLaiXe (
    idGPLX INT IDENTITY(1,1) NOT NULL,
    idNguoiDung INT NOT NULL,                                
    soGPLX VARCHAR(30) NOT NULL,                              
    hang VARCHAR(10) NOT NULL,                          
    ngayHetHan DATE NOT NULL,
    CONSTRAINT PK_giayPhepLaiXe PRIMARY KEY CLUSTERED (idGPLX),
    CONSTRAINT UQ_giayPhepLaiXe_idNguoiDung UNIQUE (idNguoiDung),
    CONSTRAINT UQ_giayPhepLaiXe_soGPLX UNIQUE (soGPLX),
    CONSTRAINT FK_giayPhepLaiXe_nguoiDung FOREIGN KEY (idNguoiDung) REFERENCES dbo.nguoiDung (idNguoiDung),
    CONSTRAINT CK_giayPhepLaiXe_hang CHECK (LEN(LTRIM(RTRIM(hang))) > 0)
);
GO

                                                                                                                
CREATE TABLE dbo.loaiXe (
    idLoaiXe INT IDENTITY(1,1) NOT NULL,
    tenLoai NVARCHAR(50) NOT NULL,
    moTa NVARCHAR(MAX) NULL,
    hangGPLXToiThieu VARCHAR(5) NOT NULL CONSTRAINT DF_loaiXe_hangGPLXToiThieu DEFAULT ('B'),                                            
    CONSTRAINT PK_loaiXe PRIMARY KEY CLUSTERED (idLoaiXe),
    CONSTRAINT UQ_loaiXe_tenLoai UNIQUE (tenLoai),
    CONSTRAINT CK_loaiXe_tenLoai CHECK (LEN(LTRIM(RTRIM(tenLoai))) > 0)
);
GO

                                                                                                                     
CREATE TABLE dbo.xe (
    idXe INT IDENTITY(1,1) NOT NULL,
    tenXe NVARCHAR(100) NOT NULL,
    bienSo VARCHAR(20) NOT NULL,                               
    hangXe NVARCHAR(50) NOT NULL,
    phienBan NVARCHAR(100) NULL,                        
    namSanXuat INT NOT NULL,
    mauSac NVARCHAR(30) NULL,
    soCho TINYINT NOT NULL,                          
    hopSo NVARCHAR(20) NOT NULL,                            
    nhienLieu NVARCHAR(20) NOT NULL,                                        
    giaThueNgay DECIMAL(18,2) NOT NULL,                         
    giaThueTuan DECIMAL(18,2) NOT NULL,                                                  
    tienDatCoc DECIMAL(18,2) NOT NULL CONSTRAINT DF_xe_tienDatCoc DEFAULT (0),                                                       
    trangThai INT NOT NULL CONSTRAINT DF_xe_trangThai DEFAULT (1),                                                             
    moTa NVARCHAR(MAX) NULL,
    hinhAnhDaiDien VARCHAR(255) NULL,
    idLoaiXe INT NOT NULL,
    CONSTRAINT PK_xe PRIMARY KEY CLUSTERED (idXe),
    CONSTRAINT UQ_xe_bienSo UNIQUE (bienSo),
    CONSTRAINT FK_xe_loaiXe FOREIGN KEY (idLoaiXe) REFERENCES dbo.loaiXe (idLoaiXe),
    CONSTRAINT CK_xe_bienSo CHECK (LEN(LTRIM(RTRIM(bienSo))) > 0),
    CONSTRAINT CK_xe_namSanXuat CHECK (namSanXuat BETWEEN 1886 AND 2100),
    CONSTRAINT CK_xe_soCho CHECK (soCho > 0),
    CONSTRAINT CK_xe_giaThueNgay CHECK (giaThueNgay >= 0),
    CONSTRAINT CK_xe_giaThueTuan CHECK (giaThueTuan >= 0),
    CONSTRAINT CK_xe_tienDatCoc CHECK (tienDatCoc >= 0),
    CONSTRAINT CK_xe_trangThai CHECK (trangThai IN (1, 2, 3, 4)),
    CONSTRAINT CK_xe_hopSo CHECK (hopSo IN (N'Tự động', N'Số sàn')),
    CONSTRAINT CK_xe_nhienLieu CHECK (nhienLieu IN (N'Xăng', N'Dầu', N'Điện', N'Hybrid'))
);
GO

                                                                                                                    
CREATE TABLE dbo.hinhAnhXe (
    idHinhAnhXe INT IDENTITY(1,1) NOT NULL,
    duongDanAnh VARCHAR(255) NOT NULL,
    idXe INT NOT NULL,
    CONSTRAINT PK_hinhAnhXe PRIMARY KEY CLUSTERED (idHinhAnhXe),
    CONSTRAINT UQ_hinhAnhXe_idXe_duongDan UNIQUE (idXe, duongDanAnh),
    CONSTRAINT FK_hinhAnhXe_xe FOREIGN KEY (idXe) REFERENCES dbo.xe (idXe)
);
GO

                                                                                               
CREATE TABLE dbo.diemGiaoNhan (
    idDiem INT IDENTITY(1,1) NOT NULL,
    tenDiem NVARCHAR(150) NOT NULL,
    diaChi NVARCHAR(255) NOT NULL,
    trangThai BIT NOT NULL CONSTRAINT DF_diemGiaoNhan_trangThai DEFAULT (1),
    CONSTRAINT PK_diemGiaoNhan PRIMARY KEY CLUSTERED (idDiem),
    CONSTRAINT UQ_diemGiaoNhan_tenDiem UNIQUE (tenDiem)
);
GO

                                                                                                        
CREATE TABLE dbo.yeuCauThue (
    idYeuCau INT IDENTITY(1,1) NOT NULL,
    idNguoiDung INT NOT NULL,                           
    idNguoiTao INT NULL,                                                       
    idXe INT NOT NULL,
    ngayNhan DATETIME2(0) NOT NULL,            
    ngayTra DATETIME2(0) NOT NULL,          
    idDiemNhan INT NOT NULL,
    idDiemTra INT NOT NULL,
    trangThai INT NOT NULL CONSTRAINT DF_yeuCauThue_trangThai DEFAULT (1),                                                
    ngayTao DATETIME2(0) NOT NULL CONSTRAINT DF_yeuCauThue_ngayTao DEFAULT (DATEADD(HOUR, 7, SYSUTCDATETIME())),
    hanGiuCho DATETIME2(0) NOT NULL CONSTRAINT DF_yeuCauThue_hanGiuCho DEFAULT (DATEADD(HOUR, 24, DATEADD(HOUR, 7, SYSUTCDATETIME()))),                              
    CONSTRAINT PK_yeuCauThue PRIMARY KEY CLUSTERED (idYeuCau),
    CONSTRAINT FK_yeuCauThue_khach FOREIGN KEY (idNguoiDung) REFERENCES dbo.nguoiDung (idNguoiDung),
    CONSTRAINT FK_yeuCauThue_nguoiTao FOREIGN KEY (idNguoiTao) REFERENCES dbo.nguoiDung (idNguoiDung),
    CONSTRAINT FK_yeuCauThue_xe FOREIGN KEY (idXe) REFERENCES dbo.xe (idXe),
    CONSTRAINT FK_yeuCauThue_diemNhan FOREIGN KEY (idDiemNhan) REFERENCES dbo.diemGiaoNhan (idDiem),
    CONSTRAINT FK_yeuCauThue_diemTra FOREIGN KEY (idDiemTra) REFERENCES dbo.diemGiaoNhan (idDiem),
    CONSTRAINT CK_yeuCauThue_thoiGian CHECK (ngayTra > ngayNhan AND DATEDIFF(MINUTE, ngayNhan, ngayTra) >= 240 AND ngayTra <= DATEADD(DAY, 30, ngayNhan)),
    CONSTRAINT CK_yeuCauThue_trangThai CHECK (trangThai IN (1, 2, 3))
);
GO

                                                                                                                                            
CREATE TABLE dbo.bangGia (
    idBangGia INT IDENTITY(1,1) NOT NULL,
    idLoaiXe INT NOT NULL,
    ngayBatDau DATETIME2(0) NOT NULL,
    ngayKetThuc DATETIME2(0) NOT NULL,
    heSo DECIMAL(5,2) NOT NULL CONSTRAINT DF_bangGia_heSo DEFAULT (1),
    trangThai BIT NOT NULL CONSTRAINT DF_bangGia_trangThai DEFAULT (1),
    CONSTRAINT PK_bangGia PRIMARY KEY CLUSTERED (idBangGia),
    CONSTRAINT FK_bangGia_loaiXe FOREIGN KEY (idLoaiXe) REFERENCES dbo.loaiXe (idLoaiXe),
    CONSTRAINT CK_bangGia_thoiGian CHECK (ngayKetThuc > ngayBatDau),
    CONSTRAINT CK_bangGia_heSo CHECK (heSo > 0)
);
GO

                                                                                                  
CREATE TABLE dbo.uuDai (
    idUuDai INT IDENTITY(1,1) NOT NULL,
    maUuDai VARCHAR(30) NOT NULL,
    tenUuDai NVARCHAR(150) NOT NULL,
    moTa NVARCHAR(MAX) NULL,
    phanTramGiam DECIMAL(5,2) NOT NULL,
    ngayBatDau DATETIME2(0) NOT NULL,
    ngayKetThuc DATETIME2(0) NOT NULL,
    trangThai BIT NOT NULL CONSTRAINT DF_uuDai_trangThai DEFAULT (1),
    CONSTRAINT PK_uuDai PRIMARY KEY CLUSTERED (idUuDai),
    CONSTRAINT UQ_uuDai_maUuDai UNIQUE (maUuDai),
    CONSTRAINT CK_uuDai_phanTramGiam CHECK (phanTramGiam > 0 AND phanTramGiam <= 100),
    CONSTRAINT CK_uuDai_thoiGian CHECK (ngayKetThuc > ngayBatDau)
);
GO

                                                                                                                   
CREATE TABLE dbo.uuDaiXe (
    idUuDai INT NOT NULL,
    idXe INT NOT NULL,
    CONSTRAINT PK_uuDaiXe PRIMARY KEY CLUSTERED (idUuDai, idXe),
    CONSTRAINT FK_uuDaiXe_uuDai FOREIGN KEY (idUuDai) REFERENCES dbo.uuDai (idUuDai),
    CONSTRAINT FK_uuDaiXe_xe FOREIGN KEY (idXe) REFERENCES dbo.xe (idXe)
);
GO

                                                                                                                     
CREATE TABLE dbo.chinhSachPhuPhi (
    idChinhSach INT IDENTITY(1,1) NOT NULL,
    idLoaiXe INT NOT NULL,
    anHanPhut INT NOT NULL CONSTRAINT DF_chinhSachPhuPhi_anHanPhut DEFAULT (120),                           
    hanMucKmNgay INT NOT NULL CONSTRAINT DF_chinhSachPhuPhi_hanMucKmNgay DEFAULT (200),                             
    donGiaKm DECIMAL(18,2) NOT NULL CONSTRAINT DF_chinhSachPhuPhi_donGiaKm DEFAULT (5000),                                     
    CONSTRAINT PK_chinhSachPhuPhi PRIMARY KEY CLUSTERED (idChinhSach),
    CONSTRAINT UQ_chinhSachPhuPhi_idLoaiXe UNIQUE (idLoaiXe),
    CONSTRAINT FK_chinhSachPhuPhi_loaiXe FOREIGN KEY (idLoaiXe) REFERENCES dbo.loaiXe (idLoaiXe),
    CONSTRAINT CK_chinhSachPhuPhi_anHanPhut CHECK (anHanPhut >= 0),
    CONSTRAINT CK_chinhSachPhuPhi_hanMucKmNgay CHECK (hanMucKmNgay >= 0),
    CONSTRAINT CK_chinhSachPhuPhi_donGiaKm CHECK (donGiaKm >= 0)
);
GO

                                                                                                       
CREATE TABLE dbo.lichBaoTri (
    idLichBaoTri INT IDENTITY(1,1) NOT NULL,
    idXe INT NOT NULL,
    loai NVARCHAR(50) NOT NULL,
    moTa NVARCHAR(255) NULL,
    tgBatDau DATETIME2(0) NOT NULL,
    tgKetThuc DATETIME2(0) NOT NULL,
    chiPhi DECIMAL(18,2) NOT NULL CONSTRAINT DF_lichBaoTri_chiPhi DEFAULT (0),
    CONSTRAINT PK_lichBaoTri PRIMARY KEY CLUSTERED (idLichBaoTri),
    CONSTRAINT FK_lichBaoTri_xe FOREIGN KEY (idXe) REFERENCES dbo.xe (idXe),
    CONSTRAINT CK_lichBaoTri_thoiGian CHECK (tgKetThuc > tgBatDau),
    CONSTRAINT CK_lichBaoTri_chiPhi CHECK (chiPhi >= 0)
);
GO

                                                                                                                               
CREATE TABLE dbo.hopDong (
    idHopDong INT IDENTITY(1,1) NOT NULL,
    maHopDong VARCHAR(50) NOT NULL,                                        
    ngayTao DATETIME2(0) NOT NULL CONSTRAINT DF_hopDong_ngayTao DEFAULT (DATEADD(HOUR, 7, SYSUTCDATETIME())),
    ngayBatDauThue DATETIME2(0) NOT NULL,            
    ngayKetThucThue DATETIME2(0) NOT NULL,          
    tongTienGoc DECIMAL(18,2) NOT NULL CONSTRAINT DF_hopDong_tongTienGoc DEFAULT (0),                                                              
    idUuDai INT NULL,                                               
    tenUuDaiApDung NVARCHAR(150) NULL,                                         
    phanTramApDung DECIMAL(5,2) NULL,                                             
    tienGiamGia DECIMAL(18,2) NOT NULL CONSTRAINT DF_hopDong_tienGiamGia DEFAULT (0),                                                            
    tongTienThanhToan AS (tongTienGoc - tienGiamGia) PERSISTED NOT NULL,                                                      
    tienDatCoc DECIMAL(18,2) NOT NULL CONSTRAINT DF_hopDong_tienDatCoc DEFAULT (0),                                                       
    trangThai INT NOT NULL CONSTRAINT DF_hopDong_trangThai DEFAULT (0),                                                                       
    lyDoHuy NVARCHAR(255) NULL,                         
    hanGiuCho DATETIME2(0) NULL,                                             
    idNguoiDung INT NOT NULL,                            
    idNguoiTao INT NULL,                                      
    idYeuCau INT NULL,                                                      
    idDiemNhan INT NOT NULL,
    idDiemTra INT NOT NULL,
    CONSTRAINT PK_hopDong PRIMARY KEY CLUSTERED (idHopDong),
    CONSTRAINT UQ_hopDong_maHopDong UNIQUE (maHopDong),
    CONSTRAINT FK_hopDong_uuDai FOREIGN KEY (idUuDai) REFERENCES dbo.uuDai (idUuDai),
    CONSTRAINT FK_hopDong_khach FOREIGN KEY (idNguoiDung) REFERENCES dbo.nguoiDung (idNguoiDung),
    CONSTRAINT FK_hopDong_nguoiTao FOREIGN KEY (idNguoiTao) REFERENCES dbo.nguoiDung (idNguoiDung),
    CONSTRAINT FK_hopDong_yeuCau FOREIGN KEY (idYeuCau) REFERENCES dbo.yeuCauThue (idYeuCau),
    CONSTRAINT FK_hopDong_diemNhan FOREIGN KEY (idDiemNhan) REFERENCES dbo.diemGiaoNhan (idDiem),
    CONSTRAINT FK_hopDong_diemTra FOREIGN KEY (idDiemTra) REFERENCES dbo.diemGiaoNhan (idDiem),
    CONSTRAINT CK_hopDong_thoiGian CHECK (ngayKetThucThue > ngayBatDauThue AND DATEDIFF(MINUTE, ngayBatDauThue, ngayKetThucThue) >= 240 AND ngayKetThucThue <= DATEADD(DAY, 30, ngayBatDauThue)),
    CONSTRAINT CK_hopDong_tien CHECK (tongTienGoc >= 0 AND tienGiamGia >= 0 AND tienGiamGia <= tongTienGoc AND tienDatCoc >= 0),
    CONSTRAINT CK_hopDong_trangThai CHECK (trangThai IN (0, 1, 2, 3, 4)),
    CONSTRAINT CK_hopDong_uuDai CHECK ((idUuDai IS NULL AND tenUuDaiApDung IS NULL AND phanTramApDung IS NULL AND tienGiamGia = 0) OR (idUuDai IS NOT NULL AND tenUuDaiApDung IS NOT NULL AND phanTramApDung BETWEEN 0.01 AND 100))
);
GO

                                                                                                                               
CREATE TABLE dbo.chiTietHopDong (
    idChiTietHopDong INT IDENTITY(1,1) NOT NULL,
    idHopDong INT NOT NULL,                                                 
    idXe INT NOT NULL,
    giaThueNgayTaiThoiDiem DECIMAL(18,2) NOT NULL,                                                    
    giaThueTuanTaiThoiDiem DECIMAL(18,2) NOT NULL,                                 
    soNgayThue INT NOT NULL,                                                                     
    soTuanThue INT NOT NULL CONSTRAINT DF_chiTietHopDong_soTuanThue DEFAULT (0),                                                   
    thanhTienGoc AS (CONVERT(DECIMAL(18,2), soTuanThue * giaThueTuanTaiThoiDiem + (soNgayThue - 7 * soTuanThue) * giaThueNgayTaiThoiDiem)) PERSISTED NOT NULL,                                                 
    CONSTRAINT PK_chiTietHopDong PRIMARY KEY CLUSTERED (idChiTietHopDong),
    CONSTRAINT UQ_chiTietHopDong_idHopDong UNIQUE (idHopDong),
    CONSTRAINT UQ_chiTietHopDong_HopDong_Xe UNIQUE (idHopDong, idXe),
    CONSTRAINT FK_chiTietHopDong_hopDong FOREIGN KEY (idHopDong) REFERENCES dbo.hopDong (idHopDong),
    CONSTRAINT FK_chiTietHopDong_xe FOREIGN KEY (idXe) REFERENCES dbo.xe (idXe),
    CONSTRAINT CK_chiTietHopDong_gia CHECK (giaThueNgayTaiThoiDiem >= 0 AND giaThueTuanTaiThoiDiem >= 0),
    CONSTRAINT CK_chiTietHopDong_soNgayThue CHECK (soNgayThue > 0),
    CONSTRAINT CK_chiTietHopDong_soTuanThue CHECK (soTuanThue >= 0 AND soTuanThue * 7 <= soNgayThue)
);
GO

                                                                                                                             
CREATE TABLE dbo.bienBanBanGiao (
    idBienBanBanGiao INT IDENTITY(1,1) NOT NULL,
    idHopDong INT NOT NULL,
    ngayBanGiao DATETIME2(0) NULL,
    soKmGiao INT NULL,
    mucNhienLieuGiao TINYINT NULL,                               
    tinhTrangLucGiao NVARCHAR(MAX) NULL,
    phuKienGiao NVARCHAR(255) NULL,
    ngayNhanLai DATETIME2(0) NULL,
    soKmNhan INT NULL,
    mucNhienLieuNhan TINYINT NULL,
    tinhTrangLucNhan NVARCHAR(MAX) NULL,
    phuKienNhan NVARCHAR(255) NULL,
    chiPhiPhatSinh DECIMAL(18,2) NOT NULL CONSTRAINT DF_bienBanBanGiao_chiPhiPhatSinh DEFAULT (0),                                                  
    CONSTRAINT PK_bienBanBanGiao PRIMARY KEY CLUSTERED (idBienBanBanGiao),
    CONSTRAINT UQ_bienBanBanGiao_idHopDong UNIQUE (idHopDong),
    CONSTRAINT FK_bienBanBanGiao_hopDong FOREIGN KEY (idHopDong) REFERENCES dbo.hopDong (idHopDong),
    CONSTRAINT CK_bienBanBanGiao_soKmGiao CHECK (soKmGiao IS NULL OR soKmGiao >= 0),
    CONSTRAINT CK_bienBanBanGiao_soKmNhan CHECK (soKmNhan IS NULL OR soKmNhan >= 0),
    CONSTRAINT CK_bienBanBanGiao_soKm CHECK (soKmNhan IS NULL OR soKmGiao IS NULL OR soKmNhan >= soKmGiao),
    CONSTRAINT CK_bienBanBanGiao_nhienLieu CHECK ((mucNhienLieuGiao IS NULL OR mucNhienLieuGiao BETWEEN 0 AND 100) AND (mucNhienLieuNhan IS NULL OR mucNhienLieuNhan BETWEEN 0 AND 100)),
    CONSTRAINT CK_bienBanBanGiao_thoiGian CHECK (ngayNhanLai IS NULL OR (ngayBanGiao IS NOT NULL AND ngayNhanLai > ngayBanGiao)),
    CONSTRAINT CK_bienBanBanGiao_chiPhi CHECK (chiPhiPhatSinh >= 0)
);
GO

                                                                                                                        
CREATE TABLE dbo.anhBienBan (
    idAnh INT IDENTITY(1,1) NOT NULL,
    idBienBanBanGiao INT NOT NULL,
    duongDanAnh VARCHAR(255) NOT NULL,
    loaiAnh INT NOT NULL,                             
    CONSTRAINT PK_anhBienBan PRIMARY KEY CLUSTERED (idAnh),
    CONSTRAINT FK_anhBienBan_bienBan FOREIGN KEY (idBienBanBanGiao) REFERENCES dbo.bienBanBanGiao (idBienBanBanGiao),
    CONSTRAINT CK_anhBienBan_loaiAnh CHECK (loaiAnh IN (1, 2))
);
GO

                                                                                                                            
CREATE TABLE dbo.thanhToan (
    idThanhToan INT IDENTITY(1,1) NOT NULL,
    maGiaoDich VARCHAR(30) NOT NULL,                                            
    idHopDong INT NOT NULL,
    soTien DECIMAL(18,2) NOT NULL,                                                    
    loaiThanhToan INT NOT NULL,                                                                                          
    phuongThuc NVARCHAR(50) NULL,                                                
    ngayThanhToan DATETIME2(0) NOT NULL CONSTRAINT DF_thanhToan_ngayThanhToan DEFAULT (DATEADD(HOUR, 7, SYSUTCDATETIME())),
    trangThai INT NOT NULL CONSTRAINT DF_thanhToan_trangThai DEFAULT (1),                                                   
    nguoiThucHien INT NOT NULL,                                              
    CONSTRAINT PK_thanhToan PRIMARY KEY CLUSTERED (idThanhToan),
    CONSTRAINT UQ_thanhToan_maGiaoDich UNIQUE (maGiaoDich),
    CONSTRAINT FK_thanhToan_hopDong FOREIGN KEY (idHopDong) REFERENCES dbo.hopDong (idHopDong),
    CONSTRAINT FK_thanhToan_nguoiThucHien FOREIGN KEY (nguoiThucHien) REFERENCES dbo.nguoiDung (idNguoiDung),
    CONSTRAINT CK_thanhToan_soTien CHECK (soTien > 0),
    CONSTRAINT CK_thanhToan_loaiThanhToan CHECK (loaiThanhToan IN (1, 2, 3, 4, 5)),
    CONSTRAINT CK_thanhToan_trangThai CHECK (trangThai IN (0, 1)),
    CONSTRAINT CK_thanhToan_phuongThuc CHECK (phuongThuc IS NULL OR phuongThuc IN (N'Tiền mặt', N'Chuyển khoản', N'Cổng thử nghiệm'))
);
GO

                                                                                                                                          
CREATE TABLE dbo.danhGia (
    idDanhGia INT IDENTITY(1,1) NOT NULL,
    soSao TINYINT NOT NULL,               
    noiDung NVARCHAR(MAX) NULL,
    ngayDanhGia DATETIME2(0) NOT NULL CONSTRAINT DF_danhGia_ngayDanhGia DEFAULT (DATEADD(HOUR, 7, SYSUTCDATETIME())),
    idHopDong INT NOT NULL,
    idXe INT NOT NULL,
    CONSTRAINT PK_danhGia PRIMARY KEY CLUSTERED (idDanhGia),
    CONSTRAINT UQ_danhGia_HopDong_Xe UNIQUE (idHopDong, idXe),
    CONSTRAINT FK_danhGia_chiTietHopDong FOREIGN KEY (idHopDong, idXe) REFERENCES dbo.chiTietHopDong (idHopDong, idXe),
    CONSTRAINT CK_danhGia_soSao CHECK (soSao BETWEEN 1 AND 5)
);
GO

                                                                                                                                               
CREATE TABLE dbo.lichSuHopDong (
    idLichSu INT IDENTITY(1,1) NOT NULL,
    idHopDong INT NOT NULL,
    trangThaiCu INT NULL,                     
    trangThaiMoi INT NOT NULL,
    thoiDiem DATETIME2(0) NOT NULL CONSTRAINT DF_lichSuHopDong_thoiDiem DEFAULT (DATEADD(HOUR, 7, SYSUTCDATETIME())),
    idNguoiThucHien INT NOT NULL,
    ghiChu NVARCHAR(255) NULL,
    CONSTRAINT PK_lichSuHopDong PRIMARY KEY CLUSTERED (idLichSu),
    CONSTRAINT FK_lichSuHopDong_hopDong FOREIGN KEY (idHopDong) REFERENCES dbo.hopDong (idHopDong),
    CONSTRAINT FK_lichSuHopDong_nguoiDung FOREIGN KEY (idNguoiThucHien) REFERENCES dbo.nguoiDung (idNguoiDung),
    CONSTRAINT CK_lichSuHopDong_cu CHECK (trangThaiCu IS NULL OR trangThaiCu IN (0, 1, 2, 3, 4)),
    CONSTRAINT CK_lichSuHopDong_moi CHECK (trangThaiMoi IN (0, 1, 2, 3, 4))
);
GO

                                                                                                                                            
CREATE TABLE dbo.thongBao (
    idThongBao INT IDENTITY(1,1) NOT NULL,
    idNguoiDung INT NOT NULL,
    idHopDong INT NULL,
    loai VARCHAR(30) NOT NULL,
    noiDung NVARCHAR(MAX) NOT NULL,
    trangThaiGui INT NOT NULL,                                
    thoiDiem DATETIME2(0) NOT NULL CONSTRAINT DF_thongBao_thoiDiem DEFAULT (DATEADD(HOUR, 7, SYSUTCDATETIME())),
    CONSTRAINT PK_thongBao PRIMARY KEY CLUSTERED (idThongBao),
    CONSTRAINT FK_thongBao_nguoiDung FOREIGN KEY (idNguoiDung) REFERENCES dbo.nguoiDung (idNguoiDung),
    CONSTRAINT FK_thongBao_hopDong FOREIGN KEY (idHopDong) REFERENCES dbo.hopDong (idHopDong),
    CONSTRAINT CK_thongBao_trangThaiGui CHECK (trangThaiGui IN (1, 2, 3)),
    CONSTRAINT CK_thongBao_loai CHECK (loai IN ('XAC_NHAN_HOP_DONG', 'HUY_HOP_DONG', 'NHAC_DAT_COC', 'NHAC_TRA_XE', 'QUA_HAN', 'HET_HAN_GIU_CHO'))
);
GO

                                                                                                                         
CREATE TABLE dbo.nhatKyKiemToan (
    idNhatKy BIGINT IDENTITY(1,1) NOT NULL,
    idNguoiThucHien INT NULL,                                       
    doiTuong VARCHAR(30) NOT NULL,                                                      
    idDoiTuong VARCHAR(50) NULL,
    hanhDong VARCHAR(50) NOT NULL,
    giaTriCu NVARCHAR(MAX) NULL,
    giaTriMoi NVARCHAR(MAX) NULL,
    thoiDiem DATETIME2(0) NOT NULL CONSTRAINT DF_nhatKyKiemToan_thoiDiem DEFAULT (DATEADD(HOUR, 7, SYSUTCDATETIME())),
    CONSTRAINT PK_nhatKyKiemToan PRIMARY KEY CLUSTERED (idNhatKy),
    CONSTRAINT FK_nhatKyKiemToan_nguoiDung FOREIGN KEY (idNguoiThucHien) REFERENCES dbo.nguoiDung (idNguoiDung)
);
GO


                                 

CREATE NONCLUSTERED INDEX IX_xe_idLoaiXe ON dbo.xe (idLoaiXe);
CREATE NONCLUSTERED INDEX IX_xe_trangThai ON dbo.xe (trangThai);

CREATE NONCLUSTERED INDEX IX_yeuCauThue_idXe_trangThai ON dbo.yeuCauThue (idXe, trangThai);
CREATE NONCLUSTERED INDEX IX_yeuCauThue_idNguoiDung ON dbo.yeuCauThue (idNguoiDung);

CREATE NONCLUSTERED INDEX IX_bangGia_idLoaiXe ON dbo.bangGia (idLoaiXe);

CREATE NONCLUSTERED INDEX IX_lichBaoTri_idXe ON dbo.lichBaoTri (idXe);

CREATE NONCLUSTERED INDEX IX_hopDong_trangThai_ngay ON dbo.hopDong (trangThai, ngayBatDauThue, ngayKetThucThue);
CREATE NONCLUSTERED INDEX IX_hopDong_idNguoiDung ON dbo.hopDong (idNguoiDung);
CREATE UNIQUE NONCLUSTERED INDEX UX_hopDong_idYeuCau ON dbo.hopDong (idYeuCau) WHERE idYeuCau IS NOT NULL;

CREATE NONCLUSTERED INDEX IX_chiTietHopDong_idXe ON dbo.chiTietHopDong (idXe);

CREATE NONCLUSTERED INDEX IX_anhBienBan_idBienBanBanGiao ON dbo.anhBienBan (idBienBanBanGiao);

CREATE NONCLUSTERED INDEX IX_thanhToan_idHopDong ON dbo.thanhToan (idHopDong);

CREATE NONCLUSTERED INDEX IX_lichSuHopDong_idHopDong ON dbo.lichSuHopDong (idHopDong);

CREATE NONCLUSTERED INDEX IX_thongBao_idNguoiDung ON dbo.thongBao (idNguoiDung);

CREATE NONCLUSTERED INDEX IX_nhatKyKiemToan_thoiDiem ON dbo.nhatKyKiemToan (thoiDiem);
CREATE NONCLUSTERED INDEX IX_nhatKyKiemToan_idNguoiThucHien ON dbo.nhatKyKiemToan (idNguoiThucHien);

GO


                                                                     

                                                                                       
                                                       
                                                                                             
                                                  
CREATE VIEW dbo.vLichXe
AS
SELECT ct.idXe,
       h.idHopDong,
       h.maHopDong,
       h.trangThai AS trangThaiHopDong,
       h.ngayBatDauThue AS batDau,
       CASE WHEN bb.ngayNhanLai IS NOT NULL THEN bb.ngayNhanLai
            WHEN h.trangThai = 2 THEN CAST('9999-12-31T23:59:59' AS DATETIME2(0))
            ELSE h.ngayKetThucThue
       END AS ketThuc,
       N'HopDong' AS nguon
FROM dbo.hopDong AS h
JOIN dbo.chiTietHopDong AS ct ON ct.idHopDong = h.idHopDong
LEFT JOIN dbo.bienBanBanGiao AS bb ON bb.idHopDong = h.idHopDong
WHERE h.trangThai IN (1, 2)
   OR (h.trangThai = 0 AND h.hanGiuCho > DATEADD(HOUR, 7, SYSUTCDATETIME()))
UNION ALL
SELECT yc.idXe, NULL, NULL, yc.trangThai, yc.ngayNhan, yc.ngayTra, N'YeuCau'
FROM dbo.yeuCauThue AS yc
WHERE yc.trangThai = 1
  AND yc.hanGiuCho > DATEADD(HOUR, 7, SYSUTCDATETIME())
UNION ALL
SELECT lb.idXe, NULL, NULL, NULL, lb.tgBatDau, lb.tgKetThuc, N'BaoTri'
FROM dbo.lichBaoTri AS lb
WHERE lb.tgKetThuc > DATEADD(HOUR, 7, SYSUTCDATETIME());
GO
                                                                                       
CREATE VIEW dbo.vHopDongTongHop
AS
SELECT h.idHopDong,
       h.maHopDong,
       h.trangThai,
       h.ngayBatDauThue,
       h.ngayKetThucThue,
       h.tongTienGoc,
       h.tienGiamGia,
       h.tongTienThanhToan,
       h.tienDatCoc,
       kh.hoTen AS tenKhachHang,
       kh.email AS emailKhachHang,
       x.idXe,
       x.tenXe,
       x.bienSo,
       CASE WHEN h.trangThai = 2 AND bb.ngayNhanLai IS NULL
                 AND h.ngayKetThucThue < DATEADD(HOUR, 7, SYSUTCDATETIME())
            THEN 1 ELSE 0 END AS quaHan,
       CASE WHEN h.trangThai IN (1, 2) AND bb.ngayNhanLai IS NULL
                 AND h.ngayKetThucThue >= DATEADD(HOUR, 7, SYSUTCDATETIME())
                 AND h.ngayKetThucThue < DATEADD(HOUR, 24, DATEADD(HOUR, 7, SYSUTCDATETIME()))
            THEN 1 ELSE 0 END AS sapDenHan
FROM dbo.hopDong AS h
JOIN dbo.chiTietHopDong AS ct ON ct.idHopDong = h.idHopDong
JOIN dbo.xe AS x ON x.idXe = ct.idXe
JOIN dbo.nguoiDung AS kh ON kh.idNguoiDung = h.idNguoiDung
LEFT JOIN dbo.bienBanBanGiao AS bb ON bb.idHopDong = h.idHopDong;
GO

                                                                        
                                                                     
CREATE FUNCTION dbo.fnXeKhaDung (@batDau DATETIME2(0), @ketThuc DATETIME2(0))
RETURNS TABLE
AS
RETURN
(
    SELECT x.idXe, x.tenXe, x.bienSo, x.giaThueNgay, x.giaThueTuan, x.tienDatCoc
    FROM dbo.xe AS x
    WHERE x.trangThai NOT IN (3, 4)
      AND NOT EXISTS (
            SELECT 1
            FROM dbo.vLichXe AS v
            WHERE v.idXe = x.idXe
              AND @batDau < v.ketThuc
              AND v.batDau < @ketThuc)
);
GO


                                                                                    

                                                                                                                                       
CREATE TRIGGER dbo.trg_chiTietHopDong_KhongChongLich
ON dbo.chiTietHopDong
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now DATETIME2(0) = DATEADD(HOUR, 7, SYSUTCDATETIME());
    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.hopDong AS h1 ON h1.idHopDong = i.idHopDong
        WHERE h1.trangThai IN (0, 1, 2)
          AND (
               EXISTS (SELECT 1 FROM dbo.vLichXe AS v
                       WHERE v.idXe = i.idXe
                         AND (v.nguon = N'BaoTri' OR (v.nguon = N'HopDong' AND v.idHopDong <> i.idHopDong))
                         AND h1.ngayBatDauThue < v.ketThuc AND v.batDau < h1.ngayKetThucThue)
            OR EXISTS (SELECT 1 FROM dbo.yeuCauThue AS yc
                       WHERE yc.idXe = i.idXe AND yc.trangThai = 1 AND yc.hanGiuCho > @now
                         AND yc.idYeuCau <> ISNULL(h1.idYeuCau, -1)
                         AND h1.ngayBatDauThue < yc.ngayTra AND yc.ngayNhan < h1.ngayKetThucThue)
          ))
    BEGIN
        RAISERROR (N'Xe bị chồng lịch thuê hoặc lịch bảo trì (BR-01, BR-11, mã lỗi 409).', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

                                                                                                                                  
CREATE TRIGGER dbo.trg_yeuCauThue_KhongChongLich
ON dbo.yeuCauThue
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now DATETIME2(0) = DATEADD(HOUR, 7, SYSUTCDATETIME());
    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.xe AS x ON x.idXe = i.idXe
        WHERE x.trangThai IN (3, 4)
           OR EXISTS (SELECT 1 FROM dbo.vLichXe AS v
                      WHERE v.idXe = i.idXe AND v.nguon IN (N'HopDong', N'BaoTri')
                        AND v.batDau < i.ngayTra AND i.ngayNhan < v.ketThuc)
           OR EXISTS (SELECT 1 FROM dbo.yeuCauThue AS yc
                      WHERE yc.idXe = i.idXe AND yc.trangThai = 1 AND yc.hanGiuCho > @now
                        AND yc.idYeuCau <> i.idYeuCau
                        AND yc.ngayNhan < i.ngayTra AND i.ngayNhan < yc.ngayTra)
    )
    BEGIN
        RAISERROR (N'Xe không khả dụng trong khoảng thời gian yêu cầu (BR-01, BR-11, mã lỗi 409).', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

                                                                                      
CREATE TRIGGER dbo.trg_hopDong_KhongChongLichKhiDoiNgay
ON dbo.hopDong
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF (UPDATE(ngayBatDauThue) OR UPDATE(ngayKetThucThue))
       AND EXISTS (
            SELECT 1
            FROM inserted AS i
            JOIN dbo.chiTietHopDong AS ct ON ct.idHopDong = i.idHopDong
            WHERE i.trangThai IN (0, 1, 2)
              AND EXISTS (SELECT 1 FROM dbo.vLichXe AS v
                          WHERE v.idXe = ct.idXe
                            AND (v.nguon IN (N'BaoTri', N'YeuCau') OR v.idHopDong <> i.idHopDong)
                            AND i.ngayBatDauThue < v.ketThuc AND v.batDau < i.ngayKetThucThue))
    BEGIN
        RAISERROR (N'Đổi ngày thuê làm chồng lịch xe (BR-01, BR-11, mã lỗi 409).', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

                                                                                            
CREATE TRIGGER dbo.trg_lichBaoTri_KhongChongHopDong
ON dbo.lichBaoTri
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        WHERE EXISTS (SELECT 1 FROM dbo.vLichXe AS v
                      WHERE v.idXe = i.idXe AND v.nguon = N'HopDong' AND v.trangThaiHopDong IN (1, 2)
                        AND v.batDau < i.tgKetThuc AND i.tgBatDau < v.ketThuc))
    BEGIN
        RAISERROR (N'Lịch bảo trì trùng hợp đồng đã xác nhận hoặc đang thuê (BR-11, mã lỗi 409).', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

                                                                           
                                           
CREATE TRIGGER dbo.trg_hopDong_ChuyenTrangThai
ON dbo.hopDong
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(trangThai) AND EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN deleted AS d ON d.idHopDong = i.idHopDong
        WHERE i.trangThai <> d.trangThai
          AND NOT ((d.trangThai = 0 AND i.trangThai IN (1, 4))
                OR (d.trangThai = 1 AND i.trangThai IN (2, 4))
                OR (d.trangThai = 2 AND i.trangThai = 3)))
    BEGIN
        RAISERROR (N'Chuyển trạng thái hợp đồng không hợp lệ theo bảng mục 3.8 (BR-08).', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

                                                         
CREATE TRIGGER dbo.trg_yeuCauThue_ChuyenTrangThai
ON dbo.yeuCauThue
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(trangThai) AND EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN deleted AS d ON d.idYeuCau = i.idYeuCau
        WHERE i.trangThai <> d.trangThai
          AND NOT (d.trangThai = 1 AND i.trangThai IN (2, 3)))
    BEGIN
        RAISERROR (N'Chuyển trạng thái yêu cầu thuê không hợp lệ (BR-08).', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

                                                                             
                                                                                                                    
CREATE TRIGGER dbo.trg_xe_ChuyenTrangThai
ON dbo.xe
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(trangThai) AND EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN deleted AS d ON d.idXe = i.idXe
        WHERE i.trangThai <> d.trangThai
          AND NOT ((d.trangThai = 1 AND i.trangThai IN (2, 3, 4))
                OR (d.trangThai = 2 AND i.trangThai IN (1, 3))
                OR (d.trangThai = 3 AND i.trangThai = 1)))
    BEGIN
        RAISERROR (N'Chuyển trạng thái xe không hợp lệ theo bảng mục 3.8 (BR-08).', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    IF UPDATE(trangThai) AND EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN deleted AS d ON d.idXe = i.idXe
        WHERE i.trangThai IN (3, 4) AND i.trangThai <> d.trangThai
          AND EXISTS (SELECT 1 FROM dbo.vLichXe AS v
                      WHERE v.idXe = i.idXe AND v.nguon = N'HopDong'
                        AND v.trangThaiHopDong IN (1, 2)
                        AND v.ketThuc > DATEADD(HOUR, 7, SYSUTCDATETIME())))
    BEGIN
        RAISERROR (N'Không chuyển xe sang Bảo trì hoặc Ngừng hoạt động khi còn hợp đồng Đã xác nhận hoặc Đang thuê (BR-11).', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

                                                                                                 
CREATE TRIGGER dbo.trg_nhatKyKiemToan_BatBien
ON dbo.nhatKyKiemToan
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    RAISERROR (N'Nhật ký kiểm toán chỉ được thêm, không được sửa hoặc xóa (NFR-09).', 16, 1);
    ROLLBACK TRANSACTION;
END;
GO

CREATE TRIGGER dbo.trg_lichSuHopDong_BatBien
ON dbo.lichSuHopDong
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    RAISERROR (N'Lịch sử hợp đồng chỉ được thêm, không được sửa hoặc xóa (BR-08).', 16, 1);
    ROLLBACK TRANSACTION;
END;
GO


                                                                                                                                           
CREATE OR ALTER PROCEDURE dbo.spHuyHopDongQuaHanGiuCho
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @now DATETIME2(0) = DATEADD(HOUR, 7, SYSUTCDATETIME());
    DECLARE @ds TABLE (idHopDong INT PRIMARY KEY, maHopDong VARCHAR(50), idNguoiDung INT);

    INSERT INTO @ds (idHopDong, maHopDong, idNguoiDung)
    SELECT h.idHopDong, h.maHopDong, h.idNguoiDung
    FROM dbo.hopDong AS h
    WHERE h.trangThai = 0 AND h.hanGiuCho < @now
      AND NOT EXISTS (SELECT 1 FROM dbo.thanhToan AS t
                      WHERE t.idHopDong = h.idHopDong AND t.loaiThanhToan = 1 AND t.trangThai = 1);

    BEGIN TRANSACTION;

    UPDATE h
    SET h.trangThai = 4, h.lyDoHuy = N'Hết hạn giữ chỗ chưa đặt cọc (BR-15)'
    FROM dbo.hopDong AS h
    JOIN @ds AS d ON d.idHopDong = h.idHopDong;

    INSERT INTO dbo.lichSuHopDong (idHopDong, trangThaiCu, trangThaiMoi, thoiDiem, idNguoiThucHien, ghiChu)
    SELECT d.idHopDong, 0, 4, @now, 1, N'Tự hủy do hết hạn giữ chỗ (BR-15); tài khoản hệ thống là QTV mã 1'
    FROM @ds AS d;

    INSERT INTO dbo.thongBao (idNguoiDung, idHopDong, loai, noiDung, trangThaiGui, thoiDiem)
    SELECT d.idNguoiDung, d.idHopDong, N'HUY_HOP_DONG', N'Hợp đồng ' + d.maHopDong + N' đã bị hủy do quá hạn giữ chỗ.', 1, @now
    FROM @ds AS d;

    INSERT INTO dbo.nhatKyKiemToan (idNguoiThucHien, doiTuong, idDoiTuong, hanhDong, giaTriCu, giaTriMoi, thoiDiem)
    SELECT 1, N'HopDong', CAST(d.idHopDong AS VARCHAR(50)), N'TU_HUY_QUA_HAN', N'trangThai=0', N'trangThai=4', @now
    FROM @ds AS d;

    COMMIT TRANSACTION;
END;
GO

                                                                               

                                                                                                    
                                                          
                                                               
                                                              
                                                            
                                                                                     
                                                               
                                                                                              

SET IDENTITY_INSERT dbo.vaiTro ON;
INSERT INTO dbo.vaiTro (idVaiTro, tenVaiTro, maVaiTro)
VALUES
    (1, N'Quản trị viên', N'ADMIN'),
    (2, N'Nhân viên kinh doanh', N'KINHDOANH'),
    (3, N'Nhân viên giao nhận', N'GIAONHAN'),
    (4, N'Kế toán', N'KETOAN'),
    (5, N'Khách hàng', N'KHACHHANG');
SET IDENTITY_INSERT dbo.vaiTro OFF;
GO

SET IDENTITY_INSERT dbo.nguoiDung ON;
INSERT INTO dbo.nguoiDung (idNguoiDung, hoTen, email, matKhau, ngaySinh, soDienThoai, cccd, diaChi, trangThai, soLanSai, khoaDen, maDatLaiMatKhau, hanMaDatLai, idVaiTro)
VALUES
    (1, N'Trần Gia Huy', N'giahuy.tran@gmail.com', N'AQAAAAIAAYagAAAAEGYV/aykVDotofX/2c/znTFbH5U0brovg6rEwqsybo9x5gZIEzxXFECprz0Fvr6pag==', NULL, N'0001000001', N'GT0000000001', N'Ba Đình, Hà Nội', 1, 0, NULL, NULL, NULL, 1),
    (2, N'Nguyễn Khánh Linh', N'khanhlinh.nguyen@gmail.com', N'AQAAAAIAAYagAAAAEE8OCUwfFvITJzj/o8gxKKYH9JpZCnO8sfaPpxGhNZGhwp7I7eOOkrdZvZqeJv2snQ==', NULL, N'0001000002', N'GT0000000002', N'Cầu Giấy, Hà Nội', 1, 0, NULL, NULL, NULL, 2),
    (3, N'Lê Hoàng Phúc', N'hoangphuc.le@gmail.com', N'AQAAAAIAAYagAAAAEJ0XmYmnH8fNyj72F+rPZmbddmbye1l2sqrvCUKGmZ7dbPKTdJlPFrXcWKxuHY6v7Q==', NULL, N'0001000003', N'GT0000000003', N'Thanh Xuân, Hà Nội', 1, 0, NULL, NULL, NULL, 3),
    (4, N'Phạm Ngọc Mai', N'ngocmai.pham@gmail.com', N'AQAAAAIAAYagAAAAENmGRk+nREkrbjup9m26XKv4cETlvoyFTVmyj219o1uILhJBbzxdJDmRLkpWz41FQQ==', NULL, N'0001000004', N'GT0000000004', N'Tây Hồ, Hà Nội', 1, 0, NULL, NULL, NULL, 4),
    (5, N'Vũ Minh Quân', N'minhquan.vu@gmail.com', N'AQAAAAIAAYagAAAAEBE6lJ8QI4gBd4jX7W5eKJePGPFqji6fOHLE/pbbKKN1lrRFd6U+5lrr2y8cPvgrFw==', CAST('1995-05-10' AS DATE), N'0001000005', N'GT0000000005', N'Long Biên, Hà Nội', 1, 0, NULL, NULL, NULL, 5),
    (6, N'Đặng Thu Hà', N'thuha.dang@gmail.com', N'AQAAAAIAAYagAAAAEOM33unc51/Y34zJzocBswjjZExDjBEKbNsBDrzfWtoRQGBCBOGWhSQVYK70BmP2ZQ==', CAST('1998-03-15' AS DATE), N'0001000006', N'GT0000000006', N'Hoàn Kiếm, Hà Nội', 1, 0, NULL, NULL, NULL, 5);
SET IDENTITY_INSERT dbo.nguoiDung OFF;
GO

SET IDENTITY_INSERT dbo.giayPhepLaiXe ON;
INSERT INTO dbo.giayPhepLaiXe (idGPLX, idNguoiDung, soGPLX, hang, ngayHetHan)
VALUES
    (1, 5, N'GPLX-0000000005', N'B', CAST('2029-12-31' AS DATE)),
    (2, 6, N'GPLX-0000000006', N'B', CAST('2031-06-30' AS DATE));
SET IDENTITY_INSERT dbo.giayPhepLaiXe OFF;
GO

SET IDENTITY_INSERT dbo.loaiXe ON;
INSERT INTO dbo.loaiXe (idLoaiXe, tenLoai, moTa, hangGPLXToiThieu)
VALUES
    (1, N'Sedan hạng sang', N'Xe sedan phục vụ công việc và di chuyển cao cấp.', N'B'),
    (2, N'SUV hạng sang', N'Xe gầm cao phục vụ gia đình và các chuyến đi.', N'B'),
    (3, N'Xe thể thao', N'Xe thể thao dành cho trải nghiệm lái.', N'B'),
    (4, N'Siêu xe', N'Xe hiệu suất cao dành cho sự kiện và trải nghiệm.', N'B'),
    (5, N'Xe mui trần', N'Xe có thể mở mui dành cho du lịch và sự kiện.', N'B');
SET IDENTITY_INSERT dbo.loaiXe OFF;
GO

SET IDENTITY_INSERT dbo.xe ON;
INSERT INTO dbo.xe (idXe, tenXe, bienSo, hangXe, phienBan, namSanXuat, mauSac, soCho, hopSo, nhienLieu, giaThueNgay, giaThueTuan, tienDatCoc, trangThai, moTa, hinhAnhDaiDien, idLoaiXe)
VALUES
    (1, N'Mercedes-Benz S-Class', N'RC-0001', N'Mercedes-Benz', N'S 450', 2023, N'Đen', 5, N'Tự động', N'Xăng', 7000000, 42000000, 3000000, 1, NULL, N'/images/vehicles/x001-s-class-black.png', 1),
    (3, N'BMW 7 Series', N'RC-0003', N'BMW', N'740i', 2024, N'Đen', 5, N'Tự động', N'Xăng', 8000000, 48000000, 3000000, 1, NULL, N'/images/vehicles/x003-bmw-740i-black.png', 1),
    (4, N'Range Rover', N'RC-0004', N'Land Rover', N'Autobiography', 2023, N'Trắng', 5, N'Tự động', N'Xăng', 10000000, 60000000, 5000000, 1, NULL, N'/images/vehicles/x004-range-rover-white.webp', 2),
    (6, N'Porsche 911', N'RC-0006', N'Porsche', N'Carrera', 2023, N'Đỏ', 4, N'Tự động', N'Xăng', 12000000, 72000000, 5000000, 1, NULL, N'/images/vehicles/x006-911-red.png', 3),
    (10, N'BMW Z4', N'RC-0010', N'BMW', N'sDrive30i', 2023, N'Xanh', 2, N'Tự động', N'Xăng', 9000000, 54000000, 3000000, 1, NULL, N'/images/vehicles/x010-z4-blue.png', 5),
    (11, N'Rolls-Royce Ghost', N'RC-REF-01', N'Rolls-Royce', NULL, 2025, NULL, 4, N'Tự động', N'Xăng', 129000000, 774000000, 5000000, 1, NULL, N'/images/catalog/richcars-rolls-royce-ghost-black-cover-768x768.webp', 1),
    (12, N'Ferrari 488 GTB', N'RC-REF-02', N'Ferrari', NULL, 2025, NULL, 2, N'Tự động', N'Xăng', 99000000, 594000000, 5000000, 1, NULL, N'/images/catalog/Ferrari-488-GTB_1-768x768.webp', 4),
    (13, N'Lamborghini Huracan', N'RC-REF-03', N'Lamborghini', NULL, 2025, NULL, 2, N'Tự động', N'Xăng', 89900000, 539400000, 5000000, 1, NULL, N'/images/catalog/Huracan-2019-768x768.webp', 4),
    (14, N'Porsche 911 Carrera', N'RC-REF-04', N'Porsche', NULL, 2025, NULL, 4, N'Tự động', N'Xăng', 39900000, 239400000, 5000000, 1, NULL, N'/images/catalog/911-768x768.jpg', 3),
    (15, N'Bentley Mulsanne', N'RC-REF-05', N'Bentley', NULL, 2025, NULL, 5, N'Tự động', N'Xăng', 39900000, 239400000, 5000000, 1, NULL, N'/images/catalog/richcars-bentley-mulsanne-black-cover-768x768.webp', 1),
    (16, N'Porsche Panamera', N'RC-REF-06', N'Porsche', NULL, 2025, NULL, 4, N'Tự động', N'Xăng', 29900000, 179400000, 5000000, 1, NULL, N'/images/catalog/PANAMERA-VN-768x768.jpg', 1),
    (17, N'Land Cruiser', N'RC-REF-07', N'Toyota', NULL, 2025, NULL, 7, N'Tự động', N'Xăng', 29900000, 179400000, 5000000, 3, NULL, N'/images/catalog/Land-Cruiser-768x768.jpg', 2),
    (18, N'Mercedes Benz S450', N'RC-REF-08', N'Mercedes-Benz', NULL, 2025, NULL, 5, N'Tự động', N'Xăng', 22900000, 137400000, 5000000, 1, NULL, N'/images/catalog/S450-768x768.jpg', 1),
    (19, N'Porsche 718 Boxster', N'RC-REF-09', N'Porsche', NULL, 2025, NULL, 2, N'Tự động', N'Xăng', 19900000, 119400000, 5000000, 1, NULL, N'/images/catalog/Porsche-718-Boxster-768x768.webp', 5),
    (20, N'Audi Q8', N'RC-REF-10', N'Audi', NULL, 2025, NULL, 5, N'Tự động', N'Xăng', 19900000, 119400000, 5000000, 1, NULL, N'/images/catalog/AUDI-Q8-768x768.jpg', 2),
    (21, N'Porsche Macan', N'RC-REF-11', N'Porsche', NULL, 2025, NULL, 5, N'Tự động', N'Xăng', 13900000, 83400000, 5000000, 1, NULL, N'/images/catalog/richcars-porsche-macan-silver-cover-768x768.webp', 2),
    (22, N'BMW Z4', N'RC-REF-12', N'BMW', NULL, 2025, NULL, 2, N'Tự động', N'Xăng', 12000000, 72000000, 5000000, 1, NULL, N'/images/catalog/Z4-768x768.jpg', 5),
    (23, N'Lexus RX350 Premium', N'RC-REF-13', N'Lexus', NULL, 2025, NULL, 5, N'Tự động', N'Xăng', 12000000, 72000000, 5000000, 1, NULL, N'/images/catalog/richcars-lexus-rx350-premium-thumbnail-768x768.webp', 2),
    (24, N'Mercedes Benz C300', N'RC-REF-14', N'Mercedes-Benz', NULL, 2025, NULL, 5, N'Tự động', N'Xăng', 5900000, 35400000, 3000000, 1, NULL, N'/images/catalog/C300-1-768x768.webp', 1);
SET IDENTITY_INSERT dbo.xe OFF;
GO

SET IDENTITY_INSERT dbo.hinhAnhXe ON;
INSERT INTO dbo.hinhAnhXe (idHinhAnhXe, duongDanAnh, idXe)
VALUES
    (1, N'/images/vehicles/x001-s-class-black.png', 1),
    (3, N'/images/vehicles/x003-bmw-740i-black.png', 3),
    (4, N'/images/vehicles/x004-range-rover-white.webp', 4),
    (6, N'/images/vehicles/x006-911-red.png', 6),
    (10, N'/images/vehicles/x010-z4-blue.png', 10),
    (11, N'/images/catalog/richcars-rolls-royce-ghost-black-cover-768x768.webp', 11),
    (12, N'/images/catalog/Ferrari-488-GTB_1-768x768.webp', 12),
    (13, N'/images/catalog/Huracan-2019-768x768.webp', 13),
    (14, N'/images/catalog/911-768x768.jpg', 14),
    (15, N'/images/catalog/richcars-bentley-mulsanne-black-cover-768x768.webp', 15),
    (16, N'/images/catalog/PANAMERA-VN-768x768.jpg', 16),
    (17, N'/images/catalog/Land-Cruiser-768x768.jpg', 17),
    (18, N'/images/catalog/S450-768x768.jpg', 18),
    (19, N'/images/catalog/Porsche-718-Boxster-768x768.webp', 19),
    (20, N'/images/catalog/AUDI-Q8-768x768.jpg', 20),
    (21, N'/images/catalog/richcars-porsche-macan-silver-cover-768x768.webp', 21),
    (22, N'/images/catalog/Z4-768x768.jpg', 22),
    (23, N'/images/catalog/richcars-lexus-rx350-premium-thumbnail-768x768.webp', 23),
    (24, N'/images/catalog/C300-1-768x768.webp', 24);
SET IDENTITY_INSERT dbo.hinhAnhXe OFF;
GO

SET IDENTITY_INSERT dbo.diemGiaoNhan ON;
INSERT INTO dbo.diemGiaoNhan (idDiem, tenDiem, diaChi, trangThai)
VALUES
    (1, N'Quầy giao nhận Cầu Giấy', N'Quận Cầu Giấy, Hà Nội', 1),
    (2, N'Quầy giao nhận Thanh Xuân', N'Quận Thanh Xuân, Hà Nội', 1);
SET IDENTITY_INSERT dbo.diemGiaoNhan OFF;
GO

SET IDENTITY_INSERT dbo.yeuCauThue ON;
INSERT INTO dbo.yeuCauThue (idYeuCau, idNguoiDung, idNguoiTao, idXe, ngayNhan, ngayTra, idDiemNhan, idDiemTra, trangThai, ngayTao, hanGiuCho)
VALUES
    (1, 6, NULL, 14, CAST('2026-12-15T08:00:00' AS DATETIME2(0)), CAST('2026-12-16T08:00:00' AS DATETIME2(0)), 1, 1, 1, CAST('2026-11-22T09:00:00' AS DATETIME2(0)), CAST('2026-11-23T09:00:00' AS DATETIME2(0))),
    (2, 5, NULL, 12, CAST('2026-12-20T08:00:00' AS DATETIME2(0)), CAST('2026-12-21T08:00:00' AS DATETIME2(0)), 1, 1, 3, CAST('2026-11-21T08:00:00' AS DATETIME2(0)), CAST('2026-11-22T08:00:00' AS DATETIME2(0))),
    (3, 5, 2, 3, CAST('2026-11-25T08:00:00' AS DATETIME2(0)), CAST('2026-11-28T08:00:00' AS DATETIME2(0)), 1, 2, 2, CAST('2026-11-20T10:00:00' AS DATETIME2(0)), CAST('2026-11-21T10:00:00' AS DATETIME2(0)));
SET IDENTITY_INSERT dbo.yeuCauThue OFF;
GO

SET IDENTITY_INSERT dbo.bangGia ON;
INSERT INTO dbo.bangGia (idBangGia, idLoaiXe, ngayBatDau, ngayKetThuc, heSo, trangThai)
VALUES
    (1, 1, CAST('2026-12-24T00:00:00' AS DATETIME2(0)), CAST('2027-01-03T00:00:00' AS DATETIME2(0)), 1.2, 1);
SET IDENTITY_INSERT dbo.bangGia OFF;
GO

SET IDENTITY_INSERT dbo.uuDai ON;
INSERT INTO dbo.uuDai (idUuDai, maUuDai, tenUuDai, moTa, phanTramGiam, ngayBatDau, ngayKetThuc, trangThai)
VALUES
    (1, N'SCLASS10', N'Ưu đãi S-Class', N'Giảm 10% tổng tiền thuê.', 10, CAST('2026-11-19T00:00:00' AS DATETIME2(0)), CAST('2026-12-20T00:00:00' AS DATETIME2(0)), 1),
    (2, N'BMW10', N'Trải nghiệm BMW', N'Giảm 10% tổng tiền thuê.', 10, CAST('2026-11-19T00:00:00' AS DATETIME2(0)), CAST('2026-12-20T00:00:00' AS DATETIME2(0)), 1),
    (3, N'SUV15', N'Hành trình SUV', N'Giảm 15% tổng tiền thuê.', 15, CAST('2026-11-19T00:00:00' AS DATETIME2(0)), CAST('2026-12-20T00:00:00' AS DATETIME2(0)), 1),
    (4, N'SPORT10', N'Cảm hứng thể thao', N'Giảm 10% tổng tiền thuê.', 10, CAST('2026-11-19T00:00:00' AS DATETIME2(0)), CAST('2026-12-20T00:00:00' AS DATETIME2(0)), 1),
    (5, N'CONVERTIBLE10', N'Chuyến đi mui trần', N'Giảm 10% tổng tiền thuê.', 10, CAST('2026-11-19T00:00:00' AS DATETIME2(0)), CAST('2026-12-20T00:00:00' AS DATETIME2(0)), 1);
SET IDENTITY_INSERT dbo.uuDai OFF;
GO

INSERT INTO dbo.uuDaiXe (idUuDai, idXe)
VALUES
    (1, 1),
    (2, 3),
    (3, 4),
    (4, 6),
    (5, 10);
GO

SET IDENTITY_INSERT dbo.chinhSachPhuPhi ON;
INSERT INTO dbo.chinhSachPhuPhi (idChinhSach, idLoaiXe, anHanPhut, hanMucKmNgay, donGiaKm)
VALUES
    (1, 1, 120, 200, 5000),
    (2, 2, 120, 200, 5000),
    (3, 3, 120, 200, 5000),
    (4, 4, 120, 200, 5000),
    (5, 5, 120, 200, 5000);
SET IDENTITY_INSERT dbo.chinhSachPhuPhi OFF;
GO

SET IDENTITY_INSERT dbo.lichBaoTri ON;
INSERT INTO dbo.lichBaoTri (idLichBaoTri, idXe, loai, moTa, tgBatDau, tgKetThuc, chiPhi)
VALUES
    (1, 17, N'Bảo dưỡng định kỳ', N'Thay dầu, kiểm tra phanh và hệ thống lái', CAST('2026-11-20T08:00:00' AS DATETIME2(0)), CAST('2026-11-25T17:00:00' AS DATETIME2(0)), 3500000);
SET IDENTITY_INSERT dbo.lichBaoTri OFF;
GO

SET IDENTITY_INSERT dbo.hopDong ON;
INSERT INTO dbo.hopDong (idHopDong, maHopDong, ngayTao, ngayBatDauThue, ngayKetThucThue, tongTienGoc, idUuDai, tenUuDaiApDung, phanTramApDung, tienGiamGia, tienDatCoc, trangThai, lyDoHuy, hanGiuCho, idNguoiDung, idNguoiTao, idYeuCau, idDiemNhan, idDiemTra)
VALUES
    (1, N'HD001', CAST('2026-11-20T13:23:00' AS DATETIME2(0)), CAST('2026-11-22T08:00:00' AS DATETIME2(0)), CAST('2026-11-24T08:00:00' AS DATETIME2(0)), 14000000, 1, N'Ưu đãi S-Class', 10, 1400000, 3000000, 2, NULL, NULL, 5, 2, NULL, 1, 1),
    (2, N'HD002', CAST('2026-11-20T13:23:00' AS DATETIME2(0)), CAST('2026-11-25T08:00:00' AS DATETIME2(0)), CAST('2026-11-28T08:00:00' AS DATETIME2(0)), 24000000, 2, N'Trải nghiệm BMW', 10, 2400000, 3000000, 1, NULL, NULL, 5, 2, 3, 1, 2),
    (3, N'HD003', CAST('2026-11-22T09:00:00' AS DATETIME2(0)), CAST('2026-11-30T08:00:00' AS DATETIME2(0)), CAST('2026-12-02T08:00:00' AS DATETIME2(0)), 20000000, 3, N'Hành trình SUV', 15, 3000000, 5000000, 0, NULL, CAST('2026-11-23T09:00:00' AS DATETIME2(0)), 6, 2, NULL, 1, 2),
    (4, N'HD004', CAST('2026-11-20T13:23:00' AS DATETIME2(0)), CAST('2026-12-05T08:00:00' AS DATETIME2(0)), CAST('2026-12-06T08:00:00' AS DATETIME2(0)), 12000000, 4, N'Cảm hứng thể thao', 10, 1200000, 5000000, 4, N'Khách đổi lịch, hủy trước 48 giờ', NULL, 5, 2, NULL, 1, 1),
    (5, N'HD005', CAST('2026-11-22T10:30:00' AS DATETIME2(0)), CAST('2026-12-10T08:00:00' AS DATETIME2(0)), CAST('2026-12-12T08:00:00' AS DATETIME2(0)), 18000000, 5, N'Chuyến đi mui trần', 10, 1800000, 3000000, 0, NULL, CAST('2026-11-23T10:30:00' AS DATETIME2(0)), 5, 2, NULL, 2, 1);
SET IDENTITY_INSERT dbo.hopDong OFF;
GO

SET IDENTITY_INSERT dbo.chiTietHopDong ON;
INSERT INTO dbo.chiTietHopDong (idChiTietHopDong, idHopDong, idXe, giaThueNgayTaiThoiDiem, giaThueTuanTaiThoiDiem, soNgayThue, soTuanThue)
VALUES
    (1, 1, 1, 7000000, 42000000, 2, 0),
    (2, 2, 3, 8000000, 48000000, 3, 0),
    (3, 3, 4, 10000000, 60000000, 2, 0),
    (4, 4, 6, 12000000, 72000000, 1, 0),
    (5, 5, 10, 9000000, 54000000, 2, 0);
SET IDENTITY_INSERT dbo.chiTietHopDong OFF;
GO

SET IDENTITY_INSERT dbo.bienBanBanGiao ON;
INSERT INTO dbo.bienBanBanGiao (idBienBanBanGiao, idHopDong, ngayBanGiao, soKmGiao, mucNhienLieuGiao, tinhTrangLucGiao, phuKienGiao, chiPhiPhatSinh)
VALUES
    (1, 1, CAST('2026-11-22T08:10:00' AS DATETIME2(0)), 15230, 100, N'Xe sạch, không trầy xước; đèn và gương hoạt động tốt', N'Bộ sạc, khăn lau', 0);
SET IDENTITY_INSERT dbo.bienBanBanGiao OFF;
GO

SET IDENTITY_INSERT dbo.thanhToan ON;
INSERT INTO dbo.thanhToan (idThanhToan, maGiaoDich, idHopDong, soTien, loaiThanhToan, phuongThuc, ngayThanhToan, trangThai, nguoiThucHien)
VALUES
    (1, N'GD000001', 1, 3000000, 1, N'Chuyển khoản', CAST('2026-11-20T14:05:00' AS DATETIME2(0)), 1, 4),
    (2, N'GD000002', 2, 3000000, 1, N'Chuyển khoản', CAST('2026-11-20T15:30:00' AS DATETIME2(0)), 1, 4),
    (3, N'GD000003', 4, 5000000, 1, N'Chuyển khoản', CAST('2026-11-20T16:00:00' AS DATETIME2(0)), 1, 4),
    (4, N'GD000004', 4, 5000000, 4, N'Chuyển khoản', CAST('2026-11-21T10:30:00' AS DATETIME2(0)), 1, 4);
SET IDENTITY_INSERT dbo.thanhToan OFF;
GO

SET IDENTITY_INSERT dbo.lichSuHopDong ON;
INSERT INTO dbo.lichSuHopDong (idLichSu, idHopDong, trangThaiCu, trangThaiMoi, thoiDiem, idNguoiThucHien, ghiChu)
VALUES
    (1, 1, NULL, 0, CAST('2026-11-20T13:23:00' AS DATETIME2(0)), 2, N'Lập hợp đồng'),
    (2, 1, 0, 1, CAST('2026-11-20T14:10:00' AS DATETIME2(0)), 2, N'Xác nhận sau khi đặt cọc'),
    (3, 1, 1, 2, CAST('2026-11-22T08:10:00' AS DATETIME2(0)), 3, N'Bàn giao xe'),
    (4, 2, NULL, 0, CAST('2026-11-20T13:23:00' AS DATETIME2(0)), 2, N'Lập hợp đồng từ yêu cầu YC003'),
    (5, 2, 0, 1, CAST('2026-11-20T15:30:00' AS DATETIME2(0)), 2, N'Xác nhận sau khi đặt cọc'),
    (6, 3, NULL, 0, CAST('2026-11-22T09:00:00' AS DATETIME2(0)), 2, N'Lập hợp đồng'),
    (7, 4, NULL, 0, CAST('2026-11-20T13:23:00' AS DATETIME2(0)), 2, N'Lập hợp đồng'),
    (8, 4, 0, 1, CAST('2026-11-20T16:00:00' AS DATETIME2(0)), 2, N'Xác nhận sau khi đặt cọc'),
    (9, 4, 1, 4, CAST('2026-11-21T10:00:00' AS DATETIME2(0)), 2, N'Khách đổi lịch, hủy trước 48 giờ (BR-14)'),
    (10, 5, NULL, 0, CAST('2026-11-22T10:30:00' AS DATETIME2(0)), 2, N'Lập hợp đồng');
SET IDENTITY_INSERT dbo.lichSuHopDong OFF;
GO

SET IDENTITY_INSERT dbo.thongBao ON;
INSERT INTO dbo.thongBao (idThongBao, idNguoiDung, idHopDong, loai, noiDung, trangThaiGui, thoiDiem)
VALUES
    (1, 5, 1, N'XAC_NHAN_HOP_DONG', N'Hợp đồng HD001 đã được xác nhận. Thời điểm nhận xe: 22/11/2026 08:00.', 1, CAST('2026-11-20T14:10:00' AS DATETIME2(0))),
    (2, 5, 2, N'XAC_NHAN_HOP_DONG', N'Hợp đồng HD002 đã được xác nhận. Thời điểm nhận xe: 25/11/2026 08:00.', 1, CAST('2026-11-20T15:30:00' AS DATETIME2(0))),
    (3, 5, 4, N'HUY_HOP_DONG', N'Hợp đồng HD004 đã được hủy. Tiền đặt cọc 5.000.000 VND được hoàn 100%.', 1, CAST('2026-11-21T10:00:00' AS DATETIME2(0))),
    (4, 6, 3, N'NHAC_DAT_COC', N'Hợp đồng HD003 đang chờ xác nhận. Vui lòng đặt cọc trước 23/11/2026 09:00.', 1, CAST('2026-11-22T09:00:00' AS DATETIME2(0)));
SET IDENTITY_INSERT dbo.thongBao OFF;
GO

SET IDENTITY_INSERT dbo.nhatKyKiemToan ON;
INSERT INTO dbo.nhatKyKiemToan (idNhatKy, idNguoiThucHien, doiTuong, idDoiTuong, hanhDong, giaTriCu, giaTriMoi, thoiDiem)
VALUES
    (1, 1, N'NguoiDung', N'1', N'DANG_NHAP_THANH_CONG', NULL, NULL, CAST('2026-11-22T07:30:00' AS DATETIME2(0))),
    (2, 2, N'HopDong', N'1', N'LAP_HOP_DONG', NULL, N'trangThai=0', CAST('2026-11-20T13:23:00' AS DATETIME2(0))),
    (3, 2, N'HopDong', N'1', N'XAC_NHAN_HOP_DONG', N'trangThai=0', N'trangThai=1', CAST('2026-11-20T14:10:00' AS DATETIME2(0))),
    (4, 3, N'HopDong', N'1', N'BAN_GIAO_XE', N'trangThai=1', N'trangThai=2', CAST('2026-11-22T08:10:00' AS DATETIME2(0))),
    (5, 1, N'Xe', N'17', N'DOI_TRANG_THAI', N'trangThai=1', N'trangThai=3', CAST('2026-11-20T08:00:00' AS DATETIME2(0))),
    (6, 4, N'ThanhToan', N'1', N'GHI_NHAN_DAT_COC', NULL, N'soTien=3000000', CAST('2026-11-20T14:05:00' AS DATETIME2(0)));
SET IDENTITY_INSERT dbo.nhatKyKiemToan OFF;
GO


                                                                          
PRINT N'=== 1. Tổng tiền gốc hợp đồng phải bằng tổng thanh tiền dòng chi tiết (kỳ vọng: OK) ===';
SELECT h.maHopDong, h.tongTienGoc, c.thanhTienGoc,
       CASE WHEN h.tongTienGoc = c.thanhTienGoc THEN N'OK' ELSE N'LỖI' END AS KetQua
FROM dbo.hopDong AS h
JOIN dbo.chiTietHopDong AS c ON c.idHopDong = h.idHopDong;

PRINT N'=== 2. Tiền giảm = ROUND(tổng gốc x phần trăm / 100, 0) (BR-10e, kỳ vọng: OK) ===';
SELECT maHopDong, tienGiamGia,
       ROUND(tongTienGoc * ISNULL(phanTramApDung, 0) / 100, 0) AS tinhTay,
       CASE WHEN tienGiamGia = ROUND(tongTienGoc * ISNULL(phanTramApDung, 0) / 100, 0) THEN N'OK' ELSE N'LỖI' END AS KetQua
FROM dbo.hopDong;

PRINT N'=== 3. Số cặp hợp đồng chồng lịch cùng một xe (BR-01, kỳ vọng: 0) ===';
SELECT COUNT(*) AS SoCapChongLich
FROM dbo.vLichXe AS a
JOIN dbo.vLichXe AS b ON a.idXe = b.idXe
                     AND a.nguon = N'HopDong' AND b.nguon = N'HopDong'
                     AND a.idHopDong < b.idHopDong
                     AND a.batDau < b.ketThuc
                     AND b.batDau < a.ketThuc;

PRINT N'=== 4. Xe khả dụng từ 01/12/2026 08:00 đến 03/12/2026 08:00 ===';
SELECT * FROM dbo.fnXeKhaDung(CAST('2026-12-01T08:00:00' AS DATETIME2(0)), CAST('2026-12-03T08:00:00' AS DATETIME2(0)));

PRINT N'=== 5. Hợp đồng và trạng thái (BR-07, BR-13) ===';
SELECT maHopDong, trangThai, tenKhachHang, tenXe, bienSo, quaHan, sapDenHan FROM dbo.vHopDongTongHop;
GO

                                                                                                            
                                                                                                      
                                                                                                                                               
                                                                                                                                 
                                                                                                                           
                                                                                                       
                                                                                       
                                                                                                     
                                                   
                                                                                                            


                                                                                                               
IF EXISTS (SELECT 1 FROM msdb.dbo.sysjobs WHERE name = N'RentCar_HuyHopDongQuaHan')
    EXEC msdb.dbo.sp_delete_job @job_name = N'RentCar_HuyHopDongQuaHan', @delete_unused_schedule = 1;
GO
EXEC msdb.dbo.sp_add_job @job_name = N'RentCar_HuyHopDongQuaHan', @enabled = 1;
GO
EXEC msdb.dbo.sp_add_jobstep @job_name = N'RentCar_HuyHopDongQuaHan', @step_name = N'Hủy hợp đồng quá hạn giữ chỗ',
     @subsystem = N'TSQL', @database_name = N'RentCarDb', @command = N'EXEC dbo.spHuyHopDongQuaHanGiuCho;';
GO
EXEC msdb.dbo.sp_add_jobschedule @job_name = N'RentCar_HuyHopDongQuaHan', @name = N'Moi 5 phut',
     @freq_type = 4, @freq_interval = 1, @freq_subday_type = 4, @freq_subday_interval = 5;
GO
EXEC msdb.dbo.sp_add_jobserver @job_name = N'RentCar_HuyHopDongQuaHan', @server_name = N'(local)';
GO

                                                                                                                 
                                                    
                                                                                        
                                                                                           
                                                                                                                     
                                                                        
                                                  
                                                              
                                                                             
                                                                                                                                               
                                                                             
                                     
  
