
USE QuanLyPhongTro15;
GO

-- 1. Tài khoản
INSERT INTO TaiKhoan (TenDangNhap, MatKhauMaHoa, VaiTro, TrangThai) VALUES
('admin', 'HASH_ADMIN_123', N'Admin', N'HoatDong'),
('chutro', 'HASH_CHUTRO_123', N'QuanLy', N'HoatDong'),
('nhanvien01', 'HASH_NV01_123', N'NhanVien', N'HoatDong'),
('khach01', 'HASH_K01_123', N'KhachThue', N'HoatDong'),
('khach02', 'HASH_K02_123', N'KhachThue', N'HoatDong');

-- 2. Đủ 15 Phòng
INSERT INTO Phong (MaPhong, TenPhong, LoaiPhong, DienTich, GiaNiemYet, TrangThai, TienNghi) VALUES
('P101', N'Phòng 101', N'Đơn', 20.0, 3000000, N'Đang thuê', N'Điều hòa, nóng lạnh, giường'),
('P102', N'Phòng 102', N'Đơn', 20.0, 3000000, N'Đang thuê', N'Điều hòa, nóng lạnh, giường'),
('P103', N'Phòng 103', N'Đôi', 28.0, 4200000, N'Trống', N'Điều hòa, nóng lạnh, tủ lạnh'),
('P104', N'Phòng 104', N'Đơn', 22.0, 3200000, N'Đã đặt', N'Điều hòa, nóng lạnh, máy giặt chung'),
('P105', N'Phòng 105', N'Đôi', 30.0, 4500000, N'Bảo trì', N'Full nội thất'),
('P201', N'Phòng 201', N'Đơn', 20.0, 3100000, N'Đang thuê', N'Điều hòa, nóng lạnh, ban công'),
('P202', N'Phòng 202', N'Đơn', 20.0, 3100000, N'Đang thuê', N'Điều hòa, nóng lạnh, ban công'),
('P203', N'Phòng 203', N'Đôi', 28.0, 4300000, N'Trống', N'Điều hòa, nóng lạnh, tủ lạnh'),
('P204', N'Phòng 204', N'Đơn', 22.0, 3300000, N'Trống', N'Điều hòa, nóng lạnh'),
('P205', N'Phòng 205', N'Đôi', 30.0, 4600000, N'Trống', N'Full nội thất'),
('P301', N'Phòng 301', N'Đơn', 20.0, 2900000, N'Đang thuê', N'Điều hòa, nóng lạnh'),
('P302', N'Phòng 302', N'Đơn', 20.0, 2900000, N'Trống', N'Điều hòa, nóng lạnh'),
('P303', N'Phòng 303', N'Đôi', 28.0, 4100000, N'Trống', N'Điều hòa, nóng lạnh, bếp riêng'),
('P304', N'Phòng 304', N'Đơn', 22.0, 3000000, N'Trống', N'Điều hòa, nóng lạnh'),
('P305', N'Phòng 305', N'Đôi', 30.0, 4400000, N'Ngừng sử dụng', N'Đang nâng cấp nội thất');

-- 3. Khách thuê
INSERT INTO KhachThue (HoTen, CCCD, DienThoai, NgaySinh, QueQuan, DiaChi, MaTK) VALUES
(N'Nguyễn Văn An', '001202000111', '0912345671', '2002-05-10', N'Hà Nội', N'Hai Bà Trưng, Hà Nội', 4),
(N'Trần Thị Bình', '001203000222', '0912345672', '2003-08-21', N'Nam Định', N'TP Nam Định', 5),
(N'Lê Minh Cường', '001201000333', '0912345673', '2001-01-15', N'Hải Phòng', N'Lê Chân, Hải Phòng', NULL),
(N'Phạm Thu Dung', '001204000444', '0912345674', '2004-11-02', N'Nghệ An', N'TP Vinh, Nghệ An', NULL),
(N'Hoàng Đức Em', '001200000555', '0912345675', '2000-03-30', N'Thanh Hóa', N'TP Thanh Hóa', NULL);

-- 4. Bảng giá điện, nước
INSERT INTO BangGia (Loai, DonGia, NgayHieuLuc) VALUES
(N'Điện', 3500, '2026-01-01'),
(N'Nước', 25000, '2026-01-01');

-- 5. Dịch vụ
INSERT INTO DichVu (TenDV, DonViTinh, DonGia) VALUES
(N'Internet Wifi', N'Phòng/tháng', 100000),
(N'Vệ sinh rác thải', N'Người/tháng', 30000),
(N'Gửi xe máy', N'Xe/tháng', 100000);

-- 6. Hợp đồng
INSERT INTO HopDong (MaHD, MaPhong, MaKhach, NgayBatDau, NgayKetThuc, GiaThue, TienCoc, DieuKhoan, TrangThai) VALUES
('HD001', 'P101', 1, '2026-06-01', '2027-05-31', 3000000, 3000000, N'Thanh toán trước ngày 05 hàng tháng', N'Đang hiệu lực'),
('HD002', 'P102', 2, '2026-07-01', '2027-06-30', 3000000, 3000000, N'Thanh toán trước ngày 05 hàng tháng', N'Đang hiệu lực'),
('HD003', 'P201', 3, '2026-08-01', '2027-07-31', 3100000, 3100000, N'Không nuôi thú cưng', N'Đang hiệu lực'),
('HD004', 'P202', 4, '2026-09-01', '2027-08-31', 3100000, 3100000, N'Giữ vệ sinh chung', N'Đang hiệu lực'),
('HD005', 'P301', 5, '2026-10-01', '2027-09-30', 2900000, 2900000, N'Thanh toán qua chuyển khoản', N'Đang hiệu lực');

-- 7. Người ở cùng
INSERT INTO NguoiO (MaHD, HoTen, QuanHe, CCCD, DienThoai) VALUES
('HD001', N'Nguyễn Văn Hùng', N'Em trai', '001205000999', '0988776655'),
('HD002', N'Trần Thị Hoa', N'Chị gái', '001200000888', '0977665544');

-- 8. Chỉ số điện nước kỳ 2026-11
INSERT INTO ChiSoDienNuoc (MaPhong, KyThanhToan, ChiSoDienCu, ChiSoDienMoi, ChiSoNuocCu, ChiSoNuocMoi, NgayGhi, NguoiGhi) VALUES
('P101', '2026-11', 120, 220, 10, 14, '2026-11-30', 3),
('P102', '2026-11', 80, 150, 8, 11, '2026-11-30', 3),
('P201', '2026-11', 50, 110, 5, 8, '2026-11-30', 3),
('P202', '2026-11', 200, 290, 15, 19, '2026-11-30', 3),
('P301', '2026-11', 40, 95, 4, 6, '2026-11-30', 3);

-- 9. Hóa đơn kỳ 2026-11
INSERT INTO HoaDon (MaHoaDon, MaHD, KyThanhToan, TienPhong, TienDien, TienNuoc, TienDichVu, PhatSinh, GiamTru, HanThanhToan, TrangThai) VALUES
('HĐN202611-01', 'HD001', '2026-11', 3000000, 350000, 100000, 230000, 0, 0, '2026-12-05', N'Đã thanh toán'),
('HĐN202611-02', 'HD002', '2026-11', 3000000, 245000, 75000, 160000, 0, 0, '2026-12-05', N'Thanh toán một phần'),
('HĐN202611-03', 'HD003', '2026-11', 3100000, 210000, 75000, 130000, 0, 0, '2026-12-05', N'Chưa thanh toán');

-- 10. Chi tiết dịch vụ hóa đơn
INSERT INTO ChiTietDichVuHoaDon (MaHoaDon, MaDV, SoLuong, DonGiaApDung) VALUES
('HĐN202611-01', 1, 1, 100000),
('HĐN202611-01', 2, 1, 30000),
('HĐN202611-01', 3, 1, 100000),
('HĐN202611-02', 1, 1, 100000),
('HĐN202611-02', 2, 2, 30000);

-- 11. Thanh toán
INSERT INTO ThanhToan (MaHoaDon, SoTien, PhuongThuc, GhiChu) VALUES
('HĐN202611-01', 3680000, N'Chuyển khoản', N'Đã thanh toán đủ'),
('HĐN202611-02', 2000000, N'Tiền mặt', N'Trả trước một phần');

-- 12. Sự cố & Chi phí
INSERT INTO SuCo (MaPhong, NoiDung, NgayBao, MucDo, TrangThai, ChiPhi) VALUES
('P105', N'Hỏng điều hòa không mát', '2026-11-20', N'Cao', N'Đang xử lý', 650000),
('P101', N'Vòi nước bồn rửa bị rò', '2026-11-10', N'Trung bình', N'Hoàn thành', 150000);

INSERT INTO ChiPhi (LoaiChiPhi, SoTien, NgayPhatSinh, NoiDung, ChungTu, MaSuCo) VALUES
(N'Sửa chữa', 150000, '2026-11-11', N'Thay vòi nước phòng P101', 'CT-SC02', 2),
(N'Internet tổng', 500000, '2026-11-05', N'Cước mạng tổng tháng 11', 'CT-NET11', NULL);
GO