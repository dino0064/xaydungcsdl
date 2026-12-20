
CREATE DATABASE QuanLyPhongTro15;
GO
USE QuanLyPhongTro15;
GO

--1. Bảng Tài khoản
CREATE TABLE TaiKhoan (
    MaTK INT IDENTITY(1,1) PRIMARY KEY,
    TenDangNhap VARCHAR(50) NOT NULL UNIQUE,
    MatKhauMaHoa VARCHAR(255) NOT NULL,
    VaiTro NVARCHAR(30) NOT NULL CHECK (VaiTro IN (N'Admin', N'QuanLy', N'NhanVien', N'KhachThue')),
    TrangThai NVARCHAR(20) NOT NULL DEFAULT N'HoatDong' CHECK (TrangThai IN (N'HoatDong', N'Khoa')),
    NgayTao DATETIME NOT NULL DEFAULT GETDATE()
);

--2. Bảng Phòng
CREATE TABLE Phong (
    MaPhong VARCHAR(10) PRIMARY KEY,
    TenPhong NVARCHAR(50) NOT NULL,
    LoaiPhong NVARCHAR(50) NOT NULL,
    DienTich DECIMAL(5,2) NOT NULL CHECK (DienTich > 0),
    GiaNiemYet DECIMAL(12,0) NOT NULL CHECK (GiaNiemYet > 0),
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Trống'
        CHECK (TrangThai IN (N'Trống', N'Đã đặt', N'Đang thuê', N'Bảo trì', N'Ngừng sử dụng')),
    TienNghi NVARCHAR(255),
    MoTa NVARCHAR(255)
);

--3. Bảng Khách thuê
CREATE TABLE KhachThue (
    MaKhach INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    CCCD VARCHAR(20) NOT NULL UNIQUE,
    DienThoai VARCHAR(15) NOT NULL,
    NgaySinh DATE,
    QueQuan NVARCHAR(150),
    DiaChi NVARCHAR(255),
    ThongTinLienHe NVARCHAR(255),
    MaTK INT NULL FOREIGN KEY REFERENCES TaiKhoan(MaTK)
);

-- 4. Bảng Hợp đồng 
CREATE TABLE HopDong (
    MaHD VARCHAR(20) PRIMARY KEY,
    MaPhong VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES Phong(MaPhong),
    MaKhach INT NOT NULL FOREIGN KEY REFERENCES KhachThue(MaKhach),
    NgayBatDau DATE NOT NULL,
    NgayKetThuc DATE NOT NULL,
    GiaThue DECIMAL(12,0) NOT NULL CHECK (GiaThue > 0),
    TienCoc DECIMAL(12,0) NOT NULL CHECK (TienCoc >= 0),
    DieuKhoan NVARCHAR(MAX),
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Đang hiệu lực'
        CHECK (TrangThai IN (N'Đang hiệu lực', N'Đã kết thúc', N'Đã hủy')),
    CONSTRAINT CHK_HD_Ngay CHECK (NgayKetThuc > NgayBatDau)
);

-- 5. Bảng Người ở cùng (thuộc 1 hợp đồng)
CREATE TABLE NguoiO (
    MaNguoiO INT IDENTITY(1,1) PRIMARY KEY,
    MaHD VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES HopDong(MaHD),
    HoTen NVARCHAR(100) NOT NULL,
    QuanHe NVARCHAR(50),
    CCCD VARCHAR(20),
    DienThoai VARCHAR(15)
);

-- 6. Bảng Giá điện/nước áp dụng theo thời gian
CREATE TABLE BangGia (
    MaGia INT IDENTITY(1,1) PRIMARY KEY,
    Loai NVARCHAR(20) NOT NULL CHECK (Loai IN (N'Điện', N'Nước')),
    DonGia DECIMAL(10,0) NOT NULL CHECK (DonGia > 0),
    NgayHieuLuc DATE NOT NULL,
    TrangThai NVARCHAR(20) NOT NULL DEFAULT N'Áp dụng'
);

-- 7. Bảng Chỉ số điện/nước 
CREATE TABLE ChiSoDienNuoc (
    MaChiSo INT IDENTITY(1,1) PRIMARY KEY,
    MaPhong VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES Phong(MaPhong),
    KyThanhToan CHAR(7) NOT NULL, -- Định dạng 'YYYY-MM'
    ChiSoDienCu INT NOT NULL CHECK (ChiSoDienCu >= 0),
    ChiSoDienMoi INT NOT NULL,
    ChiSoNuocCu INT NOT NULL CHECK (ChiSoNuocCu >= 0),
    ChiSoNuocMoi INT NOT NULL,
    NgayGhi DATE NOT NULL DEFAULT GETDATE(),
    NguoiGhi INT NULL FOREIGN KEY REFERENCES TaiKhoan(MaTK),
    CONSTRAINT CHK_Dien CHECK (ChiSoDienMoi >= ChiSoDienCu),
    CONSTRAINT CHK_Nuoc CHECK (ChiSoNuocMoi >= ChiSoNuocCu),
    CONSTRAINT UQ_Phong_Ky UNIQUE (MaPhong, KyThanhToan)
);

-- 8. Bảng Dịch vụ 
CREATE TABLE DichVu (
    MaDV INT IDENTITY(1,1) PRIMARY KEY,
    TenDV NVARCHAR(100) NOT NULL,
    DonViTinh NVARCHAR(30) NOT NULL,
    DonGia DECIMAL(12,0) NOT NULL CHECK (DonGia >= 0)
);

-- 9. Bảng Hóa đơn 
CREATE TABLE HoaDon (
    MaHoaDon VARCHAR(20) PRIMARY KEY,
    MaHD VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES HopDong(MaHD),
    KyThanhToan CHAR(7) NOT NULL, -- Định dạng 'YYYY-MM'
    TienPhong DECIMAL(12,0) NOT NULL DEFAULT 0,
    TienDien DECIMAL(12,0) NOT NULL DEFAULT 0,
    TienNuoc DECIMAL(12,0) NOT NULL DEFAULT 0,
    TienDichVu DECIMAL(12,0) NOT NULL DEFAULT 0,
    PhatSinh DECIMAL(12,0) NOT NULL DEFAULT 0,
    GiamTru DECIMAL(12,0) NOT NULL DEFAULT 0,
    TongPhaiThu AS (TienPhong + TienDien + TienNuoc + TienDichVu + PhatSinh - GiamTru) PERSISTED,
    HanThanhToan DATE NOT NULL,
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Chưa thanh toán'
        CHECK (TrangThai IN (N'Chưa thanh toán', N'Thanh toán một phần', N'Đã thanh toán')),
    CONSTRAINT UQ_HD_Ky UNIQUE (MaHD, KyThanhToan)
);

-- 10. Bảng Chi tiết dịch vụ trên hóa đơn
CREATE TABLE ChiTietDichVuHoaDon (
    MaCT INT IDENTITY(1,1) PRIMARY KEY,
    MaHoaDon VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES HoaDon(MaHoaDon),
    MaDV INT NOT NULL FOREIGN KEY REFERENCES DichVu(MaDV),
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    DonGiaApDung DECIMAL(12,0) NOT NULL CHECK (DonGiaApDung >= 0),
    ThanhTien AS (SoLuong * DonGiaApDung) PERSISTED
);

-- 11. Bảng Thanh toán 
CREATE TABLE ThanhToan (
    MaThanhToan INT IDENTITY(1,1) PRIMARY KEY,
    MaHoaDon VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES HoaDon(MaHoaDon),
    SoTien DECIMAL(12,0) NOT NULL CHECK (SoTien > 0),
    NgayThanhToan DATETIME NOT NULL DEFAULT GETDATE(),
    PhuongThuc NVARCHAR(50) NOT NULL CHECK (PhuongThuc IN (N'Tiền mặt', N'Chuyển khoản')),
    GhiChu NVARCHAR(255)
);

-- 12. Bảng Sự cố / Bảo trì (QT12)
CREATE TABLE SuCo (
    MaSuCo INT IDENTITY(1,1) PRIMARY KEY,
    MaPhong VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES Phong(MaPhong),
    NoiDung NVARCHAR(255) NOT NULL,
    NgayBao DATE NOT NULL DEFAULT GETDATE(),
    MucDo NVARCHAR(20) NOT NULL CHECK (MucDo IN (N'Thấp', N'Trung bình', N'Cao', N'Khẩn cấp')),
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Mới báo'
        CHECK (TrangThai IN (N'Mới báo', N'Đang xử lý', N'Hoàn thành', N'Hủy')),
    ChiPhi DECIMAL(12,0) NOT NULL DEFAULT 0 CHECK (ChiPhi >= 0)
);

-- 13. Bảng Chi phí vận hành
CREATE TABLE ChiPhi (
    MaChiPhi INT IDENTITY(1,1) PRIMARY KEY,
    LoaiChiPhi NVARCHAR(100) NOT NULL,
    SoTien DECIMAL(12,0) NOT NULL CHECK (SoTien > 0),
    NgayPhatSinh DATE NOT NULL DEFAULT GETDATE(),
    NoiDung NVARCHAR(255),
    ChungTu NVARCHAR(100),
    MaSuCo INT NULL FOREIGN KEY REFERENCES SuCo(MaSuCo)
);

-- 14. Bảng Nhật ký hệ thống 
CREATE TABLE NhatKy (
    MaNhatKy INT IDENTITY(1,1) PRIMARY KEY,
    NguoiThaoTac NVARCHAR(100) NOT NULL DEFAULT SYSTEM_USER,
    HanhDong NVARCHAR(50) NOT NULL,
    DoiTuong NVARCHAR(50) NOT NULL,
    KhoaChinh NVARCHAR(50),
    ChiTiet NVARCHAR(MAX),
    ThoiDiem DATETIME NOT NULL DEFAULT GETDATE()
);
GO