                                                                                   
                                                                     
                                                                                        
                                                             
USE [RentCarDb_V2];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
DECLARE @Seed TABLE(tenXe nvarchar(200),bienSo varchar(20),hangXe nvarchar(100),phienBan nvarchar(200),namSanXuat int,mauSac nvarchar(60),soCho tinyint,nhienLieu nvarchar(40),giaThueNgay decimal(18,2),giaThueTuan decimal(18,2),tienDatCoc decimal(18,2),moTa nvarchar(max),hinhAnhDaiDien varchar(255),idLoaiXe int);
INSERT @Seed VALUES
(N'Rolls-Royce Cullinan',N'RC-ADD-01',N'Rolls-Royce',N'Black Badge',2025,N'Trắng',5,N'Xăng',69000000,414000000,5000000,N'SUV siêu sang với dáng vẻ bề thế và không gian hành khách rộng rãi. Cấu hình Black Badge phù hợp cho chuyến đi nghỉ dưỡng và những dịp đón tiếp trang trọng.',N'/images/catalog/showroom-20261130/rolls-royce-cullinan-2025-black-badge.jpg',2),
(N'Bentley Continental GT',N'RC-ADD-02',N'Bentley',N'Centenary',2019,N'Trắng',4,N'Xăng',29900000,179400000,5000000,N'Mẫu grand tourer hai cửa kết hợp đường nét thanh lịch với không gian nội thất cao cấp. Ngoại thất trắng tạo hình ảnh tinh tế cho những chuyến đi cuối tuần.',N'/images/catalog/showroom-20261130/bentley-continental-gt-2019-ki-niem-100-nam.jpg',3),
(N'Bentley Bentayga',N'RC-ADD-03',N'Bentley',N'First Edition',2020,N'Trắng',5,N'Xăng',24900000,149400000,5000000,N'Bentayga mang phong cách SUV sang trọng cùng vị trí ngồi cao. Phiên bản First Edition phù hợp với hành trình gia đình hoặc sử dụng kèm tài xế.',N'/images/catalog/showroom-20261130/bentley-bentayga-first-edition-2020.jpg',2),
(N'Rolls-Royce Wraith',N'RC-ADD-04',N'Rolls-Royce',N'Coupe',2019,N'Trắng',4,N'Xăng',59900000,359400000,5000000,N'Wraith nổi bật với thân xe dài, cấu hình hai cửa và đường mui vuốt về phía sau. Ngoại thất trắng phù hợp với sự kiện và những hành trình cần dấu ấn riêng.',N'/images/catalog/showroom-20261130/rolls-royce-wraith.jpg',3),
(N'Mercedes-AMG G63',N'RC-ADD-05',N'Mercedes-Benz',N'AMG',2022,N'Đen',5,N'Xăng',24900000,149400000,5000000,N'G63 giữ phom dáng vuông vức đặc trưng của G-Class và thiết kế AMG mạnh mẽ. Xe phù hợp với người yêu SUV nổi bật và những chuyến đi cùng nhóm nhỏ.',N'/images/catalog/showroom-20261130/mercedes-amg-g63-2022-2.jpg',2),
(N'Lamborghini Urus',N'RC-ADD-06',N'Lamborghini',N'V8',2022,N'Xám',5,N'Xăng',49900000,299400000,5000000,N'Urus kết hợp phong cách Lamborghini với tính linh hoạt của một chiếc SUV. Ngoại thất xám tạo vẻ hiện đại cho hành trình cá nhân, chuyến đi nhóm hoặc sự kiện.',N'/images/catalog/showroom-20261130/lamborghini-urus-20213.jpg',2),
(N'Nissan GT-R Nismo',N'RC-ADD-07',N'Nissan',N'R35',2021,N'Xám',4,N'Xăng',29900000,179400000,5000000,N'GT-R Nismo mang diện mạo thể thao với chi tiết khí động học và điểm nhấn đỏ. Đây là lựa chọn dành cho người yêu xe hiệu năng cao của Nhật Bản.',N'/images/catalog/showroom-20261130/nissan-g-tr-nismo-r35.jpg',3),
(N'Porsche 718 Cayman',N'RC-ADD-08',N'Porsche',N'PDK',2021,N'Vàng',2,N'Xăng',19900000,119400000,5000000,N'718 Cayman là mẫu coupe hai chỗ với động cơ đặt giữa, dáng xe gọn và màu vàng nổi bật. Cấu hình hai chỗ của RentCar chỉ hỗ trợ tự lái.',N'/images/catalog/showroom-20261130/porsche-718-cayman-2021.jpg',3),
(N'Morgan Plus Six',N'RC-ADD-09',N'Morgan',N'Roadster',2023,N'Đỏ mận',2,N'Xăng',15900000,95400000,5000000,N'Morgan Plus Six kết hợp kiểu dáng roadster cổ điển với nền tảng vận hành hiện đại. Màu đỏ mận phù hợp cho những dịp cần phong cách khác biệt.',N'/images/catalog/showroom-20261130/8951.jpg',5),
(N'Mercedes-Maybach S450',N'RC-ADD-10',N'Mercedes-Benz',N'Maybach',2022,N'Đen',5,N'Xăng',24900000,149400000,5000000,N'Mercedes-Maybach S450 chú trọng không gian hàng ghế sau và vẻ ngoài trang trọng. Xe phù hợp để tiếp khách, đi công tác hoặc thuê kèm tài xế.',N'/images/catalog/showroom-20261130/mercedes-benz-s450-maybach-2022.jpg',1),
(N'Ferrari SF90 XX Stradale',N'RC-ADD-11',N'Ferrari',N'XX Stradale',2025,N'Xám đậm',2,N'Hybrid',149000000,894000000,5000000,N'SF90 XX Stradale nổi bật với cánh gió cố định và thiết kế khí động học đậm chất đường đua. Hệ truyền động hybrid kết hợp động cơ V8 tăng áp kép với mô-tơ điện.',N'/images/catalog/showroom-20261130/ferrari-sf90-xx-stradale.jpg',4),
(N'Ferrari 488 Pista Spider',N'RC-ADD-12',N'Ferrari',N'Pista Spider',2020,N'Xám bạc',2,N'Xăng',119000000,714000000,5000000,N'488 Pista Spider mang cấu hình mui mở và phong cách thể thao của Ferrari. Ngoại thất xám bạc cùng sọc trang trí tạo điểm nhấn cho bộ sưu tập siêu xe.',N'/images/catalog/showroom-20261130/ferrari-488-pista-spider.jpg',4),
(N'Lamborghini Aventador',N'RC-ADD-13',N'Lamborghini',N'LP 780-4 Ultimae',2022,N'Đen nhám',2,N'Xăng',129000000,774000000,5000000,N'Aventador Ultimae sở hữu đường nét góc cạnh và động cơ V12. Ngoại thất đen nhám mang diện mạo mạnh mẽ cho những hành trình và dịp đặc biệt.',N'/images/catalog/showroom-20261130/lamborghini-aventador-ultimae.jpg',4),
(N'McLaren 765LT Spider',N'RC-ADD-14',N'McLaren',N'LT Spider',2021,N'Xanh dương',2,N'Xăng',99000000,594000000,5000000,N'McLaren 765LT Spider kết hợp cấu hình mui mở với thân xe mang phong cách Longtail. Ngoại thất xanh dương nổi bật phù hợp để tạo điểm nhấn cho sự kiện.',N'/images/catalog/showroom-20261130/mclaren-765lt-spider.jpg',4),
(N'Lamborghini Huracan STO',N'RC-ADD-15',N'Lamborghini',N'STO',2022,N'Xám phối xanh lá',2,N'Xăng',109000000,654000000,5000000,N'Huracan STO mang phong cách đường đua với cánh gió lớn và các chi tiết khí động học rõ nét. Ngoại thất xám cùng điểm nhấn xanh lá khác biệt với Huracan hiện có trong RentCar.',N'/images/catalog/showroom-20261130/lamborghini-huracan-sto.jpg',4);
BEGIN TRY
 BEGIN TRANSACTION;
 INSERT dbo.xe(tenXe,bienSo,hangXe,phienBan,namSanXuat,mauSac,soCho,hopSo,nhienLieu,giaThueNgay,giaThueTuan,tienDatCoc,trangThai,moTa,hinhAnhDaiDien,idLoaiXe)
 SELECT s.tenXe,s.bienSo,s.hangXe,s.phienBan,s.namSanXuat,s.mauSac,s.soCho,N'Tự động',s.nhienLieu,s.giaThueNgay,s.giaThueTuan,s.tienDatCoc,1,s.moTa,s.hinhAnhDaiDien,s.idLoaiXe
 FROM @Seed s WHERE NOT EXISTS(SELECT 1 FROM dbo.xe x WITH(UPDLOCK,HOLDLOCK) WHERE x.bienSo=s.bienSo);
 DECLARE @Added int=@@ROWCOUNT;
 INSERT dbo.hinhAnhXe(duongDanAnh,idXe)
 SELECT s.hinhAnhDaiDien,x.idXe FROM @Seed s JOIN dbo.xe x ON x.bienSo=s.bienSo
 WHERE NOT EXISTS(SELECT 1 FROM dbo.hinhAnhXe a WITH(UPDLOCK,HOLDLOCK) WHERE a.idXe=x.idXe AND a.duongDanAnh=s.hinhAnhDaiDien);
 COMMIT TRANSACTION;
 SELECT @Added AS AddedVehicles;
 SELECT COUNT(*) AS AllVehicles,SUM(CASE WHEN trangThai=1 THEN 1 ELSE 0 END) AS ReadyVehicles FROM dbo.xe;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
