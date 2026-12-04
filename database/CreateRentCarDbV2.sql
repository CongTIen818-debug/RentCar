                                                                            
                                                                    
                                                                  
                                             
USE master;
GO
IF DB_ID(N'RentCarDb_V2') IS NOT NULL
BEGIN
    RAISERROR(N'RentCarDb_V2 đã tồn tại. Dừng để tránh ghi đè dữ liệu.',16,1);
    SET NOEXEC ON;
END;
GO
CREATE DATABASE RentCarDb_V2;
GO
USE RentCarDb_V2;
GO
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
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
    CONSTRAINT CK_nguoiDung_email CHECK (LEN(LTRIM(RTRIM(email))) > 0 AND CHARINDEX('@', email) > 1),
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
    namSanXuat INT NULL,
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
    ngayNhan DATETIME2(0) NOT NULL,
    ngayTra DATETIME2(0) NOT NULL,
    idDiemNhan INT NOT NULL,
    idDiemTra INT NOT NULL,
    trangThai INT NOT NULL CONSTRAINT DF_yeuCauThue_trangThai DEFAULT (1),
    ngayTao DATETIME2(0) NOT NULL CONSTRAINT DF_yeuCauThue_ngayTao DEFAULT (DATEADD(HOUR,7,SYSUTCDATETIME())),
    hanGiuCho DATETIME2(0) NOT NULL CONSTRAINT DF_yeuCauThue_hanGiuCho DEFAULT (DATEADD(HOUR,24,DATEADD(HOUR,7,SYSUTCDATETIME()))),
    CONSTRAINT PK_yeuCauThue PRIMARY KEY (idYeuCau),
    CONSTRAINT FK_yeuCauThue_khach FOREIGN KEY (idNguoiDung) REFERENCES dbo.nguoiDung(idNguoiDung),
    CONSTRAINT FK_yeuCauThue_nguoiTao FOREIGN KEY (idNguoiTao) REFERENCES dbo.nguoiDung(idNguoiDung),
    CONSTRAINT FK_yeuCauThue_diemNhan FOREIGN KEY (idDiemNhan) REFERENCES dbo.diemGiaoNhan(idDiem),
    CONSTRAINT FK_yeuCauThue_diemTra FOREIGN KEY (idDiemTra) REFERENCES dbo.diemGiaoNhan(idDiem),
    CONSTRAINT CK_yeuCauThue_thoiGian CHECK (ngayTra>ngayNhan AND DATEDIFF(SECOND,ngayNhan,ngayTra)>=14400 AND ngayTra<=DATEADD(DAY,30,ngayNhan)),
    CONSTRAINT CK_yeuCauThue_trangThai CHECK (trangThai IN (1,2,3)),
    CONSTRAINT CK_yeuCauThue_hanGiuCho CHECK (hanGiuCho>ngayTao)
);
GO
                                                                   
CREATE TABLE dbo.chiTietYeuCauThue (
    idChiTietYeuCau INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_chiTietYeuCauThue PRIMARY KEY,
    idYeuCau INT NOT NULL,
    idXe INT NOT NULL,
    coTaiXe BIT NOT NULL CONSTRAINT DF_chiTietYeuCauThue_coTaiXe DEFAULT (0),
    phiTaiXeNgay DECIMAL(18,2) NOT NULL CONSTRAINT DF_chiTietYeuCauThue_phiTaiXeNgay DEFAULT (0),
    CONSTRAINT UQ_chiTietYeuCauThue_YeuCau_Xe UNIQUE (idYeuCau,idXe),
    CONSTRAINT FK_chiTietYeuCauThue_yeuCau FOREIGN KEY (idYeuCau) REFERENCES dbo.yeuCauThue(idYeuCau),
    CONSTRAINT FK_chiTietYeuCauThue_xe FOREIGN KEY (idXe) REFERENCES dbo.xe(idXe),
    CONSTRAINT CK_chiTietYeuCauThue_taiXe CHECK (phiTaiXeNgay>=0 AND (coTaiXe=1 OR phiTaiXeNgay=0))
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
    ngayTao DATETIME2(0) NOT NULL CONSTRAINT DF_hopDong_ngayTao DEFAULT (DATEADD(HOUR,7,SYSUTCDATETIME())),
    ngayBatDauThue DATETIME2(0) NOT NULL,            
    ngayKetThucThue DATETIME2(0) NOT NULL,          
    tongTienGoc DECIMAL(18,2) NOT NULL CONSTRAINT DF_hopDong_tongTienGoc DEFAULT (0),                                                              
    idUuDai INT NULL,                                               
    tenUuDaiApDung NVARCHAR(150) NULL,                                         
    phanTramApDung DECIMAL(5,2) NULL,                                             
    tienGiamGia DECIMAL(18,2) NOT NULL CONSTRAINT DF_hopDong_tienGiamGia DEFAULT (0),                                                            
    phiTaiXe DECIMAL(18,2) NOT NULL CONSTRAINT DF_hopDong_phiTaiXe DEFAULT(0),
    thueSuatVat DECIMAL(5,4) NOT NULL CONSTRAINT DF_hopDong_thueSuatVat DEFAULT(0),
    tongTienThanhToan AS CONVERT(DECIMAL(18,2), ROUND((tongTienGoc-tienGiamGia+phiTaiXe)*(1+thueSuatVat),0)) PERSISTED NOT NULL,                                                      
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
    CONSTRAINT CK_hopDong_thoiGian CHECK (ngayKetThucThue > ngayBatDauThue AND DATEDIFF(SECOND, ngayBatDauThue, ngayKetThucThue) >= 14400 AND ngayKetThucThue <= DATEADD(DAY, 30, ngayBatDauThue)),
    CONSTRAINT CK_hopDong_tien CHECK (tongTienGoc >= 0 AND tienGiamGia >= 0 AND tienGiamGia <= tongTienGoc AND tienDatCoc >= 0),
    CONSTRAINT CK_hopDong_trangThai CHECK (trangThai IN (0, 1, 2, 3, 4)),
    CONSTRAINT CK_hopDong_phiTaiXeVat CHECK(phiTaiXe>=0 AND thueSuatVat BETWEEN 0 AND 1),
    CONSTRAINT CK_hopDong_uuDai CHECK ((idUuDai IS NULL AND tenUuDaiApDung IS NULL AND phanTramApDung IS NULL AND tienGiamGia = 0) OR (tenUuDaiApDung IS NOT NULL AND phanTramApDung BETWEEN 0.01 AND 100)),
    CONSTRAINT CK_hopDong_hanGiuCho CHECK (hanGiuCho IS NULL OR hanGiuCho > ngayTao)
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
    coTaiXe BIT NOT NULL CONSTRAINT DF_chiTietHopDong_coTaiXe DEFAULT (0),
    phiTaiXeNgay DECIMAL(18,2) NOT NULL CONSTRAINT DF_chiTietHopDong_phiTaiXeNgay DEFAULT (0),
    CONSTRAINT CK_chiTietHopDong_taiXe CHECK (phiTaiXeNgay>=0 AND (coTaiXe=1 OR phiTaiXeNgay=0)),
    CONSTRAINT PK_chiTietHopDong PRIMARY KEY CLUSTERED (idChiTietHopDong),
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
    chiTietGiaoXe NVARCHAR(MAX) NULL,
    chiTietNhanXe NVARCHAR(MAX) NULL,
    CONSTRAINT CK_bienBan_chiTietXeJson CHECK((chiTietGiaoXe IS NULL OR ISJSON(chiTietGiaoXe)=1) AND (chiTietNhanXe IS NULL OR ISJSON(chiTietNhanXe)=1)),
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
    ngayThanhToan DATETIME2(0) NOT NULL CONSTRAINT DF_thanhToan_ngayThanhToan DEFAULT (DATEADD(HOUR,7,SYSUTCDATETIME())),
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
    ngayDanhGia DATETIME2(0) NOT NULL CONSTRAINT DF_danhGia_ngayDanhGia DEFAULT (DATEADD(HOUR,7,SYSUTCDATETIME())),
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
    thoiDiem DATETIME2(0) NOT NULL CONSTRAINT DF_lichSuHopDong_thoiDiem DEFAULT (DATEADD(HOUR,7,SYSUTCDATETIME())),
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
    thoiDiem DATETIME2(0) NOT NULL CONSTRAINT DF_thongBao_thoiDiem DEFAULT (DATEADD(HOUR,7,SYSUTCDATETIME())),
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
    thoiDiem DATETIME2(0) NOT NULL CONSTRAINT DF_nhatKyKiemToan_thoiDiem DEFAULT (DATEADD(HOUR,7,SYSUTCDATETIME())),
    CONSTRAINT PK_nhatKyKiemToan PRIMARY KEY CLUSTERED (idNhatKy),
    CONSTRAINT FK_nhatKyKiemToan_nguoiDung FOREIGN KEY (idNguoiThucHien) REFERENCES dbo.nguoiDung (idNguoiDung)
);
GO


                              
                                                                                                              
                                                                             

                
CREATE NONCLUSTERED INDEX IX_xe_idLoaiXe ON dbo.xe (idLoaiXe);
CREATE NONCLUSTERED INDEX IX_nguoiDung_idVaiTro ON dbo.nguoiDung (idVaiTro);

             
CREATE NONCLUSTERED INDEX IX_yeuCauThue_trangThai ON dbo.yeuCauThue (trangThai, ngayNhan, ngayTra) INCLUDE(hanGiuCho);
CREATE NONCLUSTERED INDEX IX_chiTietYeuCauThue_idXe ON dbo.chiTietYeuCauThue(idXe,idYeuCau);
CREATE NONCLUSTERED INDEX IX_yeuCauThue_idNguoiDung ON dbo.yeuCauThue (idNguoiDung);

                               
CREATE NONCLUSTERED INDEX IX_bangGia_idLoaiXe ON dbo.bangGia (idLoaiXe, ngayBatDau, ngayKetThuc) INCLUDE (heSo, trangThai);
CREATE NONCLUSTERED INDEX IX_uuDaiXe_idXe ON dbo.uuDaiXe (idXe);
CREATE NONCLUSTERED INDEX IX_lichBaoTri_idXe ON dbo.lichBaoTri (idXe, tgKetThuc) INCLUDE (tgBatDau);

                          
CREATE NONCLUSTERED INDEX IX_hopDong_trangThai_ngay ON dbo.hopDong (trangThai, ngayBatDauThue, ngayKetThucThue) INCLUDE (hanGiuCho);
CREATE NONCLUSTERED INDEX IX_hopDong_idNguoiDung ON dbo.hopDong (idNguoiDung);
CREATE NONCLUSTERED INDEX IX_hopDong_idNguoiTao ON dbo.hopDong (idNguoiTao);
CREATE NONCLUSTERED INDEX IX_hopDong_idUuDai ON dbo.hopDong (idUuDai);
CREATE UNIQUE NONCLUSTERED INDEX UX_hopDong_idYeuCau ON dbo.hopDong (idYeuCau) WHERE idYeuCau IS NOT NULL;
CREATE NONCLUSTERED INDEX IX_chiTietHopDong_idXe ON dbo.chiTietHopDong (idXe);

                      
CREATE NONCLUSTERED INDEX IX_danhGia_idXe ON dbo.danhGia (idXe) INCLUDE (soSao);
CREATE NONCLUSTERED INDEX IX_anhBienBan_idBienBanBanGiao ON dbo.anhBienBan (idBienBanBanGiao);

                                                     
CREATE NONCLUSTERED INDEX IX_thanhToan_idHopDong ON dbo.thanhToan (idHopDong) INCLUDE (loaiThanhToan, trangThai, soTien);
CREATE NONCLUSTERED INDEX IX_thanhToan_nguoiThucHien ON dbo.thanhToan (nguoiThucHien);
CREATE NONCLUSTERED INDEX IX_lichSuHopDong_idHopDong ON dbo.lichSuHopDong (idHopDong);
CREATE NONCLUSTERED INDEX IX_thongBao_idNguoiDung ON dbo.thongBao (idNguoiDung, thoiDiem DESC);
CREATE NONCLUSTERED INDEX IX_nhatKyKiemToan_thoiDiem ON dbo.nhatKyKiemToan (thoiDiem);
CREATE NONCLUSTERED INDEX IX_nhatKyKiemToan_idNguoiThucHien ON dbo.nhatKyKiemToan (idNguoiThucHien);
CREATE NONCLUSTERED INDEX IX_nhatKyKiemToan_doiTuong ON dbo.nhatKyKiemToan (doiTuong, idDoiTuong);
GO


                                                                     

                                                                                       
                                                       
                                                                                             
                                                  
CREATE VIEW dbo.vLichXe
AS
SELECT ct.idXe,h.idHopDong,h.maHopDong,h.trangThai AS trangThaiHopDong,
       h.ngayBatDauThue AS batDau,
       CASE WHEN bb.ngayNhanLai IS NOT NULL THEN bb.ngayNhanLai
            WHEN h.trangThai=2 THEN CAST('9999-12-31T23:59:59' AS DATETIME2(0))
            ELSE h.ngayKetThucThue END AS ketThuc,
       N'HopDong' AS nguon,h.idYeuCau
FROM dbo.hopDong h JOIN dbo.chiTietHopDong ct ON ct.idHopDong=h.idHopDong
LEFT JOIN dbo.bienBanBanGiao bb ON bb.idHopDong=h.idHopDong
WHERE h.trangThai IN (1,2) OR (h.trangThai=0 AND h.hanGiuCho>DATEADD(HOUR,7,SYSUTCDATETIME()))
UNION ALL
SELECT c.idXe,NULL,NULL,r.trangThai,r.ngayNhan,r.ngayTra,N'YeuCau',r.idYeuCau
FROM dbo.yeuCauThue r JOIN dbo.chiTietYeuCauThue c ON c.idYeuCau=r.idYeuCau
WHERE r.trangThai=1 AND r.hanGiuCho>DATEADD(HOUR,7,SYSUTCDATETIME())
UNION ALL
SELECT b.idXe,NULL,NULL,NULL,b.tgBatDau,b.tgKetThuc,N'BaoTri',NULL
FROM dbo.lichBaoTri b WHERE b.tgKetThuc>DATEADD(HOUR,7,SYSUTCDATETIME());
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
                 AND h.ngayKetThucThue < DATEADD(HOUR,7,SYSUTCDATETIME())
            THEN 1 ELSE 0 END AS quaHan,
       CASE WHEN h.trangThai IN (1, 2) AND bb.ngayNhanLai IS NULL
                 AND h.ngayKetThucThue >= DATEADD(HOUR,7,SYSUTCDATETIME())
                 AND h.ngayKetThucThue < DATEADD(HOUR, 24, DATEADD(HOUR,7,SYSUTCDATETIME()))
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


                                                                                    

                                                
                                                                                                                   
                                                                                             
                                                   
                                                                                                           

                                                                                                                                    
                                                                                                                      
CREATE TRIGGER dbo.trg_chiTietHopDong_KhongChongLich ON dbo.chiTietHopDong
AFTER INSERT,UPDATE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @lock int;
    SELECT @lock=x.idXe FROM dbo.xe x WITH(UPDLOCK,HOLDLOCK)
    WHERE x.idXe IN(SELECT idXe FROM inserted);
    IF EXISTS(
        SELECT 1 FROM inserted c JOIN dbo.hopDong h ON h.idHopDong=c.idHopDong
        JOIN dbo.xe x ON x.idXe=c.idXe
        WHERE (h.trangThai IN(1,2) OR(h.trangThai=0 AND h.hanGiuCho>DATEADD(HOUR,7,SYSUTCDATETIME())))
        AND (
            (h.trangThai IN(0,1) AND x.trangThai IN(3,4))
            OR EXISTS(SELECT 1 FROM dbo.vLichXe v
                WHERE v.idXe=c.idXe AND h.ngayBatDauThue<v.ketThuc AND v.batDau<h.ngayKetThucThue
                AND NOT(v.nguon=N'HopDong' AND ISNULL(v.idHopDong,-1)=h.idHopDong)
                AND NOT(v.nguon=N'YeuCau' AND ISNULL(v.idYeuCau,-2)=ISNULL(h.idYeuCau,-1)))
        ))
    BEGIN
        RAISERROR(N'Xe bị chồng lịch thuê, giữ chỗ hoặc bảo trì (409).',16,1);
        ROLLBACK TRANSACTION; RETURN;
    END
    IF EXISTS(SELECT 1 FROM inserted c JOIN dbo.xe x ON x.idXe=c.idXe WHERE c.coTaiXe=1 AND x.soCho<=2)
    BEGIN
        RAISERROR(N'Chỉ xe trên 2 chỗ mới hỗ trợ kèm tài xế.',16,1);
        ROLLBACK TRANSACTION; RETURN;
    END
END;
GO

                                                                                                                                        
                                                                                                                                                                          
CREATE TRIGGER dbo.trg_yeuCauThue_KhongChongLich ON dbo.yeuCauThue AFTER INSERT,UPDATE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @lock int;
    SELECT @lock=x.idXe FROM dbo.xe x WITH(UPDLOCK,HOLDLOCK)
    WHERE x.idXe IN(SELECT c.idXe FROM dbo.chiTietYeuCauThue c JOIN inserted i ON i.idYeuCau=c.idYeuCau);
    IF EXISTS(
        SELECT 1 FROM dbo.yeuCauThue r JOIN dbo.chiTietYeuCauThue c ON c.idYeuCau=r.idYeuCau
        JOIN dbo.xe x ON x.idXe=c.idXe
        WHERE r.idYeuCau IN(SELECT idYeuCau FROM inserted) AND r.trangThai=1 AND r.hanGiuCho>DATEADD(HOUR,7,SYSUTCDATETIME())
        AND (x.trangThai IN(3,4)
             OR EXISTS(SELECT 1 FROM dbo.vLichXe v
                WHERE v.idXe=c.idXe AND r.ngayNhan<v.ketThuc AND v.batDau<r.ngayTra
                AND NOT(v.nguon=N'YeuCau' AND ISNULL(v.idYeuCau,-1)=r.idYeuCau)
                AND NOT(v.nguon=N'HopDong' AND ISNULL(v.idYeuCau,-1)=r.idYeuCau))))
    BEGIN
        RAISERROR(N'Xe không khả dụng trong khoảng thời gian yêu cầu (409).',16,1);
        ROLLBACK TRANSACTION; RETURN;
    END
    IF EXISTS(SELECT 1 FROM dbo.chiTietYeuCauThue c JOIN dbo.xe x ON x.idXe=c.idXe
        WHERE c.idYeuCau IN(SELECT idYeuCau FROM inserted) AND c.coTaiXe=1 AND x.soCho<=2)
    BEGIN
        RAISERROR(N'Chỉ xe trên 2 chỗ mới hỗ trợ kèm tài xế.',16,1);
        ROLLBACK TRANSACTION; RETURN;
    END
END;
GO
CREATE TRIGGER dbo.trg_chiTietYeuCauThue_KhongChongLich ON dbo.chiTietYeuCauThue AFTER INSERT,UPDATE AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @lock int;
    SELECT @lock=x.idXe FROM dbo.xe x WITH(UPDLOCK,HOLDLOCK)
    WHERE x.idXe IN(SELECT c.idXe FROM dbo.chiTietYeuCauThue c JOIN inserted i ON i.idChiTietYeuCau=c.idChiTietYeuCau);
    IF EXISTS(
        SELECT 1 FROM dbo.yeuCauThue r JOIN dbo.chiTietYeuCauThue c ON c.idYeuCau=r.idYeuCau
        JOIN dbo.xe x ON x.idXe=c.idXe
        WHERE c.idChiTietYeuCau IN(SELECT idChiTietYeuCau FROM inserted) AND r.trangThai=1 AND r.hanGiuCho>DATEADD(HOUR,7,SYSUTCDATETIME())
        AND (x.trangThai IN(3,4)
             OR EXISTS(SELECT 1 FROM dbo.vLichXe v
                WHERE v.idXe=c.idXe AND r.ngayNhan<v.ketThuc AND v.batDau<r.ngayTra
                AND NOT(v.nguon=N'YeuCau' AND ISNULL(v.idYeuCau,-1)=r.idYeuCau)
                AND NOT(v.nguon=N'HopDong' AND ISNULL(v.idYeuCau,-1)=r.idYeuCau))))
    BEGIN
        RAISERROR(N'Xe không khả dụng trong khoảng thời gian yêu cầu (409).',16,1);
        ROLLBACK TRANSACTION; RETURN;
    END
    IF EXISTS(SELECT 1 FROM dbo.chiTietYeuCauThue c JOIN dbo.xe x ON x.idXe=c.idXe
        WHERE c.idChiTietYeuCau IN(SELECT idChiTietYeuCau FROM inserted) AND c.coTaiXe=1 AND x.soCho<=2)
    BEGIN
        RAISERROR(N'Chỉ xe trên 2 chỗ mới hỗ trợ kèm tài xế.',16,1);
        ROLLBACK TRANSACTION; RETURN;
    END
END;
GO

                                                                                   
                                                                                                                       
CREATE TRIGGER dbo.trg_hopDong_KhongChongLichKhiDoiNgay ON dbo.hopDong AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT(UPDATE(ngayBatDauThue) OR UPDATE(ngayKetThucThue) OR UPDATE(trangThai) OR UPDATE(hanGiuCho)) RETURN;
    DECLARE @lock int;
    SELECT @lock=x.idXe FROM dbo.xe x WITH(UPDLOCK,HOLDLOCK)
    WHERE x.idXe IN(SELECT c.idXe FROM dbo.chiTietHopDong c JOIN inserted i ON i.idHopDong=c.idHopDong);
    IF EXISTS(
        SELECT 1 FROM inserted h JOIN dbo.chiTietHopDong c ON c.idHopDong=h.idHopDong
        JOIN dbo.xe x ON x.idXe=c.idXe
        WHERE (h.trangThai IN(1,2) OR(h.trangThai=0 AND h.hanGiuCho>DATEADD(HOUR,7,SYSUTCDATETIME())))
        AND ((h.trangThai IN(0,1) AND x.trangThai IN(3,4))
            OR EXISTS(SELECT 1 FROM dbo.vLichXe v WHERE v.idXe=c.idXe
                AND h.ngayBatDauThue<v.ketThuc AND v.batDau<h.ngayKetThucThue
                AND NOT(v.nguon=N'HopDong' AND ISNULL(v.idHopDong,-1)=h.idHopDong)
                AND NOT(v.nguon=N'YeuCau' AND ISNULL(v.idYeuCau,-2)=ISNULL(h.idYeuCau,-1)))))
    BEGIN
        RAISERROR(N'Thay đổi hợp đồng gây chồng lịch hoặc xe không sẵn sàng (409).',16,1);
        ROLLBACK TRANSACTION; RETURN;
    END
END;
GO

                                                                                         
                                                                              
CREATE TRIGGER dbo.trg_lichBaoTri_KhongChongHopDong
ON dbo.lichBaoTri
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT (UPDATE(idXe) OR UPDATE(tgBatDau) OR UPDATE(tgKetThuc))
        RETURN;

    DECLARE @khoa INT;

    SELECT @khoa = x.idXe
    FROM dbo.xe AS x WITH (UPDLOCK, HOLDLOCK)
    WHERE x.idXe IN (SELECT i.idXe FROM inserted AS i);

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
                        AND v.ketThuc > DATEADD(HOUR,7,SYSUTCDATETIME())))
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
    IF NOT EXISTS (SELECT 1 FROM deleted) RETURN;                                            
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
    IF NOT EXISTS (SELECT 1 FROM deleted) RETURN;                                            
    RAISERROR (N'Lịch sử hợp đồng chỉ được thêm, không được sửa hoặc xóa (BR-08).', 16, 1);
    ROLLBACK TRANSACTION;
END;
GO


                                                                                             
CREATE TRIGGER dbo.trg_thanhToan_ChanXoa
ON dbo.thanhToan
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM deleted) RETURN;
    RAISERROR (N'Giao dịch thanh toán không được xóa, chỉ được đảo bút toán (BR-05).', 16, 1);
    ROLLBACK TRANSACTION;
END;
GO


                                                                                                                                                               
                                                                                                                     
                                                                              
                                                                                                       
                                                                                  
CREATE OR ALTER PROCEDURE dbo.spHuyHopDongQuaHanGiuCho
    @idNguoiHeThong INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @now DATETIME2(0) = DATEADD(HOUR,7,SYSUTCDATETIME());
    DECLARE @ds TABLE (idHopDong INT NOT NULL PRIMARY KEY, maHopDong VARCHAR(50) NOT NULL, idNguoiDung INT NOT NULL);

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE h
        SET h.trangThai = 4,
            h.lyDoHuy = N'Hết hạn giữ chỗ chưa đặt cọc (BR-15)'
        OUTPUT inserted.idHopDong, inserted.maHopDong, inserted.idNguoiDung INTO @ds (idHopDong, maHopDong, idNguoiDung)
        FROM dbo.hopDong AS h
        WHERE h.trangThai = 0
          AND h.hanGiuCho < @now
          AND NOT EXISTS (SELECT 1 FROM dbo.thanhToan AS t
                          WHERE t.idHopDong = h.idHopDong AND t.loaiThanhToan = 1 AND t.trangThai = 1);

        INSERT INTO dbo.lichSuHopDong (idHopDong, trangThaiCu, trangThaiMoi, thoiDiem, idNguoiThucHien, ghiChu)
        SELECT d.idHopDong, 0, 4, @now, @idNguoiHeThong, N'Tự hủy do hết hạn giữ chỗ (BR-15)'
        FROM @ds AS d;

        INSERT INTO dbo.thongBao (idNguoiDung, idHopDong, loai, noiDung, trangThaiGui, thoiDiem)
        SELECT d.idNguoiDung, d.idHopDong, 'HUY_HOP_DONG', N'Hợp đồng ' + d.maHopDong + N' đã bị hủy do quá hạn giữ chỗ.', 1, @now
        FROM @ds AS d;

        INSERT INTO dbo.nhatKyKiemToan (idNguoiThucHien, doiTuong, idDoiTuong, hanhDong, giaTriCu, giaTriMoi, thoiDiem)
        SELECT @idNguoiHeThong, 'HopDong', CAST(d.idHopDong AS VARCHAR(50)), 'TU_HUY_QUA_HAN', N'trangThai=0', N'trangThai=4', @now
        FROM @ds AS d;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO


GO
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
GO
SET NOEXEC OFF;
GO

                                                                                        
EXEC sys.sp_addextendedproperty @name=N'RentCar.TimeStorage', @value=N'Asia/Ho_Chi_Minh';
GO
