
USE QuanLyPhongTro15;
GO

-- -------------------- A. VIEW --------------------
-- View 1: Danh sách trạng thái phòng kèm khách đang thuê
CREATE VIEW vw_TinhTrangPhong AS
SELECT 
    p.MaPhong, p.TenPhong, p.LoaiPhong, p.DienTich, p.GiaNiemYet, p.TrangThai,
    hd.MaHD, kt.HoTen AS TenKhachThue, kt.DienThoai, hd.NgayKetThuc
FROM Phong p
LEFT JOIN HopDong hd ON p.MaPhong = hd.MaPhong AND hd.TrangThai = N'Đang hiệu lực'
LEFT JOIN KhachThue kt ON hd.MaKhach = kt.MaKhach;
GO

-- View 2: Tổng hợp công nợ theo hóa đơn
CREATE VIEW vw_CongNo AS
SELECT 
    hd.MaHoaDon, hd.MaHD, hdg.MaPhong, kt.HoTen AS KhachThue,
    hd.KyThanhToan, hd.TongPhaiThu,
    ISNULL(SUM(tt.SoTien), 0) AS DaThanhToan,
    (hd.TongPhaiThu - ISNULL(SUM(tt.SoTien), 0)) AS ConNo,
    hd.HanThanhToan, hd.TrangThai
FROM HoaDon hd
JOIN HopDong hdg ON hd.MaHD = hdg.MaHD
JOIN KhachThue kt ON hdg.MaKhach = kt.MaKhach
LEFT JOIN ThanhToan tt ON hd.MaHoaDon = tt.MaHoaDon
GROUP BY hd.MaHoaDon, hd.MaHD, hdg.MaPhong, kt.HoTen, hd.KyThanhToan, hd.TongPhaiThu, hd.HanThanhToan, hd.TrangThai;
GO

-- -------------------- B. FUNCTION --------------------
-- Function: Tính số tiền còn nợ của một hóa đơn
CREATE FUNCTION fn_TinhCongNoHoaDon (@MaHoaDon VARCHAR(20))
RETURNS DECIMAL(12,0)
AS
BEGIN
    DECLARE @TongPhaiThu DECIMAL(12,0) = 0;
    DECLARE @DaTra DECIMAL(12,0) = 0;

    SELECT @TongPhaiThu = TongPhaiThu FROM HoaDon WHERE MaHoaDon = @MaHoaDon;
    SELECT @DaTra = ISNULL(SUM(SoTien), 0) FROM ThanhToan WHERE MaHoaDon = @MaHoaDon;

    RETURN (@TongPhaiThu - @DaTra);
END;
GO

-- -------------------- C. STORED PROCEDURE --------------------
-- SP 1: Tự động lập hóa đơn cho một hợp đồng theo kỳ (dựa trên chỉ số & bảng giá)
CREATE PROCEDURE sp_LapHoaDon
    @MaHoaDon VARCHAR(20),
    @MaHD VARCHAR(20),
    @KyThanhToan CHAR(7),
    @TienDichVu DECIMAL(12,0),
    @PhatSinh DECIMAL(12,0) = 0,
    @GiamTru DECIMAL(12,0) = 0,
    @HanThanhToan DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaPhong VARCHAR(10), @GiaThue DECIMAL(12,0);
    DECLARE @DienTieuThu INT = 0, @NuocTieuThu INT = 0;
    DECLARE @DonGiaDien DECIMAL(10,0) = 0, @DonGiaNuoc DECIMAL(10,0) = 0;

    SELECT @MaPhong = MaPhong, @GiaThue = GiaThue
    FROM HopDong WHERE MaHD = @MaHD AND TrangThai = N'Đang hiệu lực';

    IF @MaPhong IS NULL
    BEGIN
        RAISERROR(N'Hợp đồng không tồn tại hoặc không còn hiệu lực.', 16, 1);
        RETURN;
    END

    SELECT @DienTieuThu = (ChiSoDienMoi - ChiSoDienCu),
           @NuocTieuThu = (ChiSoNuocMoi - ChiSoNuocCu)
    FROM ChiSoDienNuoc WHERE MaPhong = @MaPhong AND KyThanhToan = @KyThanhToan;

    SELECT TOP 1 @DonGiaDien = DonGia FROM BangGia WHERE Loai = N'Điện' ORDER BY NgayHieuLuc DESC;
    SELECT TOP 1 @DonGiaNuoc = DonGia FROM BangGia WHERE Loai = N'Nước' ORDER BY NgayHieuLuc DESC;

    INSERT INTO HoaDon (MaHoaDon, MaHD, KyThanhToan, TienPhong, TienDien, TienNuoc, TienDichVu, PhatSinh, GiamTru, HanThanhToan)
    VALUES (@MaHoaDon, @MaHD, @KyThanhToan, @GiaThue, @DienTieuThu * @DonGiaDien, @NuocTieuThu * @DonGiaNuoc, @TienDichVu, @PhatSinh, @GiamTru, @HanThanhToan);
END;
GO

-- SP 2: Thống kê doanh thu, chi phí theo tháng
CREATE PROCEDURE sp_BaoCaoDoanhThuThang
    @KyThanhToan CHAR(7) -- 'YYYY-MM'
AS
BEGIN
    SELECT 
        @KyThanhToan AS Ky,
        ISNULL((SELECT SUM(TongPhaiThu) FROM HoaDon WHERE KyThanhToan = @KyThanhToan), 0) AS TongPhaiThu,
        ISNULL((SELECT SUM(SoTien) FROM ThanhToan tt JOIN HoaDon hd ON tt.MaHoaDon = hd.MaHoaDon WHERE hd.KyThanhToan = @KyThanhToan), 0) AS ThucThu,
        ISNULL((SELECT SUM(SoTien) FROM ChiPhi WHERE FORMAT(NgayPhatSinh, 'yyyy-MM') = @KyThanhToan), 0) AS TongChiPhi;
END;
GO

-- -------------------- D. TRIGGER --------------------
-- Trigger 1 (QT02, QT03, QT06): Kiểm tra chồng lấn hợp đồng & tự chuyển phòng sang 'Đang thuê'
CREATE TRIGGER trg_KiemTraVaCapNhatHopDong
ON HopDong
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN HopDong h ON i.MaPhong = h.MaPhong AND i.MaHD <> h.MaHD
        WHERE h.TrangThai = N'Đang hiệu lực'
          AND i.TrangThai = N'Đang hiệu lực'
          AND i.NgayBatDau <= h.NgayKetThuc
          AND i.NgayKetThuc >= h.NgayBatDau
    )
    BEGIN
        RAISERROR(N'QT03: Phòng đã có hợp đồng hiệu lực trong khoảng thời gian bị chồng lấn!', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    UPDATE p
    SET p.TrangThai = N'Đang thuê'
    FROM Phong p
    JOIN inserted i ON p.MaPhong = i.MaPhong
    WHERE i.TrangThai = N'Đang hiệu lực';

    INSERT INTO NhatKy (HanhDong, DoiTuong, KhoaChinh, ChiTiet)
    SELECT N'INSERT', N'HopDong', i.MaHD, N'Tạo hợp đồng cho phòng ' + i.MaPhong
    FROM inserted i;
END;
GO

-- Trigger 2 (QT10, QT11): Không cho thanh toán vượt quá công nợ & tự cập nhật trạng thái hóa đơn
CREATE TRIGGER trg_KiemTraThanhToan
ON ThanhToan
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN HoaDon hd ON i.MaHoaDon = hd.MaHoaDon
        CROSS APPLY (SELECT ISNULL(SUM(SoTien), 0) AS TongDaTra FROM ThanhToan WHERE MaHoaDon = i.MaHoaDon) t
        WHERE t.TongDaTra > hd.TongPhaiThu
    )
    BEGIN
        RAISERROR(N'QT10: Số tiền thanh toán vượt quá tổng phải thu của hóa đơn!', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    UPDATE hd
    SET hd.TrangThai = CASE 
        WHEN t.TongDaTra >= hd.TongPhaiThu THEN N'Đã thanh toán'
        WHEN t.TongDaTra > 0 THEN N'Thanh toán một phần'
        ELSE N'Chưa thanh toán'
    END
    FROM HoaDon hd
    JOIN inserted i ON hd.MaHoaDon = i.MaHoaDon
    CROSS APPLY (SELECT ISNULL(SUM(SoTien), 0) AS TongDaTra FROM ThanhToan WHERE MaHoaDon = hd.MaHoaDon) t;

    INSERT INTO NhatKy (HanhDong, DoiTuong, KhoaChinh, ChiTiet)
    SELECT N'INSERT', N'ThanhToan', CAST(i.MaThanhToan AS NVARCHAR(50)), N'Thu ' + CAST(i.SoTien AS NVARCHAR(20)) + N' cho HĐ ' + i.MaHoaDon
    FROM inserted i;
END;
GO