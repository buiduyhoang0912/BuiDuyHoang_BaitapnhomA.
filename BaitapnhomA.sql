/*
PHẦN A – PHÂN TÍCH NGHIỆP VỤ
A1. Phân tích hệ thống
Hệ thống cần quản lý: Khách hàng , Sản phẩm, Danh mục , Đơn hàng và Chi tiết đơn hàng.
Dữ liệu thay đổi: Thông tin cá nhân khách hàng, giá bán hiện tại của sản phẩm, số lượng tồn kho.
Dữ liệu cần cố định: Giá tại thời điểm mua, địa chỉ nhận hàng của từng đơn, trạng thái thanh toán.

A2. Phân loại dữ liệu
Dữ liệu thay đổi : Là những thông tin cập nhật liên tục. Ví dụ: gia_niem_yet của sản phẩm. Nếu sửa ở đây, giá cũ sẽ mất đi.
Dữ liệu giữ lịch sử : Là những thông tin ghi lại lịch sử giao dịch. Ví dụ: gia_luc_mua. Dữ liệu này phải được copy từ bảng Sản phẩm
sang bảng Chi tiết đơn hàng để không bị biến động sau này.

A3. Phân tích vấn đề
Sai lệch địa chỉ: Do thiết kế đang lấy trực tiếp địa chỉ từ bảng Người dùng. Khi người dùng đổi địa chỉ mới, đơn hàng cũ bị tham chiếu sai.
Sai lệch giá: Do đơn hàng đang lấy giá từ bảng Sản phẩm thay vì lưu một bản sao giá lúc mua vào hóa đơn.
Tồn kho: Hệ thống thiếu bước kiểm tra số lượng trước khi cho phép INSERT đơn hàng vào database.

PHẦN B – THIẾT KẾ HỆ THỐNG
B1 & B2. Giải pháp và Mô hình dữ liệu
Để giải quyết các vấn đề trên, thiết kế cần thêm các cột "Snapshot" (chụp lại khoảnh khắc mua hàng):
Bảng DonHang: Thêm cột dia_chi_giao_hang để lưu địa chỉ lúc đặt đơn.
Bảng ChiTietDonHang: Thêm cột gia_luc_mua để chốt số tiền khách trả.
B3. Giải pháp nghiệp vụ

Đảm bảo tồn kho: Trước khi tạo đơn, thực hiện kiểm tra so_luong_ton >= so_luong_mua. Nếu thỏa mãn thì mới trừ kho và tạo đơn.
*/
-- d1. tao bang
create table danhmuc (
    ma_danh_muc int primary key auto_increment,
    ten_danh_muc varchar(100)
);

create table nguoidung (
    ma_nguoi_dung int primary key auto_increment,
    ho_ten varchar(100),
    email varchar(100),
    dia_chi_mac_dinh text
);

create table sanpham (
    ma_san_pham int primary key auto_increment,
    ten_san_pham varchar(200),
    gia_hien_tai decimal(15,2),
    so_luong_ton int,
    ma_danh_muc int,
    foreign key (ma_danh_muc) references danhmuc(ma_danh_muc)
);

create table donhang (
    ma_don_hang int primary key auto_increment,
    ma_nguoi_dung int,
    ngay_dat datetime default current_timestamp,
    tong_tien decimal(15,2),
    trang_thai enum('cho', 'dathanhtoan', 'huy'),
    dia_chi_luc_mua text,
    foreign key (ma_nguoi_dung) references nguoidung(ma_nguoi_dung)
);

create table chitietdonhang (
    ma_chi_tiet int primary key auto_increment,
    ma_don_hang int,
    ma_san_pham int,
    so_luong int,
    gia_luc_mua decimal(15,2),
    foreign key (ma_don_hang) references donhang(ma_don_hang),
    foreign key (ma_san_pham) references sanpham(ma_san_pham)
);

-- d2. du lieu mau
insert into danhmuc (ten_danh_muc) values 
	('dien tu'), 
    ('gia dung'), 
    ('thoi trang'), 
    ('sach'), 
    ('my pham');

insert into nguoidung (ho_ten, email, dia_chi_mac_dinh) 
values 
	('nguyen van hoang', 'hoang@gmail.com', 'hai phong'),
	('tran thi hang', 'hang@gmail.com', 'ha noi'),
	('le van nam', 'nam@gmail.com', 'da nang'),
	('pham minh duc', 'duc@gmail.com', 'tp hcm'),
	('do thu trang', 'trang@gmail.com', 'can tho');

insert into sanpham (ten_san_pham, gia_hien_tai, so_luong_ton, ma_danh_muc) values 
	('chuot khong day', 200000, 10, 1),
	('ban phim co', 800000, 5, 1),
	('ao thun nam', 150000, 20, 3),
	('sach sql co ban', 120000, 15, 4),
	('kem chong nang', 300000, 8, 5);

insert into donhang (ma_nguoi_dung, tong_tien, trang_thai, dia_chi_luc_mua) values 
	(1, 200000, 'dathanhtoan', 'hai phong'),
	(2, 800000, 'cho', 'ha noi'),
	(1, 300000, 'dathanhtoan', 'hai phong - dia chi moi'),
	(3, 150000, 'huy', 'da nang'),
	(4, 300000, 'dathanhtoan', 'tp hcm');

insert into chitietdonhang (ma_don_hang, ma_san_pham, so_luong, gia_luc_mua) values 
	(1, 1, 1, 200000),
	(2, 2, 1, 800000),
	(3, 5, 1, 300000),
	(4, 3, 1, 150000),
	(5, 5, 1, 300000);

-- d3. truy van
-- q1: lay danh sach don hang
select dh.ma_don_hang, dh.ngay_dat, nd.ho_ten, dh.tong_tien 
from donhang dh 
join nguoidung nd 
	on dh.ma_nguoi_dung = nd.ma_nguoi_dung;

-- q2: tim san pham thuoc danh muc 'dien tu' (electronics)
select sp.* 
from sanpham sp 
join danhmuc dm 
	on sp.ma_danh_muc = dm.ma_danh_muc 
where dm.ten_danh_muc = 'dien tu';

-- q3: tim danh sach nguoi dung
select ma_nguoi_dung, ho_ten, email 
from nguoidung;

-- q4: tinh tong tien tat ca don hang
select sum(tong_tien) as tong_doanh_thu 
from donhang;

-- q5: tinh tong so luong ban theo tung san pham
select sp.ma_san_pham, sp.ten_san_pham, sum(ct.so_luong) as tong_so_luong 
from chitietdonhang ct 
join sanpham sp 
	on ct.ma_san_pham = sp.ma_san_pham 
group by sp.ma_san_pham, sp.ten_san_pham;

-- q6: tim san pham co so luong ban lon nhat
select sp.ma_san_pham, sp.ten_san_pham, sum(ct.so_luong) as tong_ban 
from chitietdonhang ct 
join sanpham sp 
	on ct.ma_san_pham = sp.ma_san_pham 
group by sp.ma_san_pham, sp.ten_san_pham 
order by tong_ban desc 
limit 1;

-- q7: danh sach don hang kem so luong san pham trong don
select dh.ma_don_hang, nd.ho_ten, dh.tong_tien, sum(ct.so_luong) as so_luong_sp 
from donhang dh 
join nguoidung nd 
	on dh.ma_nguoi_dung = nd.ma_nguoi_dung 
join chitietdonhang ct 
	on dh.ma_don_hang = ct.ma_don_hang 
group by dh.ma_don_hang, nd.ho_ten, dh.tong_tien;

-- q8: tim san pham chua bao gio duoc mua (khong co trong chi tiet don hang)
select * 
from sanpham 
where ma_san_pham not in (select distinct ma_san_pham from chitietdonhang);

-- q9: danh sach nguoi dung da tung mua hang va so don cua ho
select nd.ma_nguoi_dung, nd.ho_ten, count(dh.ma_don_hang) as so_don_da_mua 
from nguoidung nd 
join donhang dh 
	on nd.ma_nguoi_dung = dh.ma_nguoi_dung 
group by nd.ma_nguoi_dung, nd.ho_ten;

-- q10: san pham co gia cao hon gia trung binh
select * 
from sanpham 
where gia_hien_tai > (select avg(gia_hien_tai) from sanpham);

-- q11: nguoi dung chi tieu nhieu hon muc trung binh cua tat ca nguoi dung
select nd.ma_nguoi_dung, nd.ho_ten, sum(dh.tong_tien) as tong_chi 
from nguoidung nd 
join donhang dh 
	on nd.ma_nguoi_dung = dh.ma_nguoi_dung 
group by nd.ma_nguoi_dung, nd.ho_ten 
having tong_chi > (select avg(tong_chi_tung_nguoi) from (
    select sum(tong_tien) as tong_chi_tung_nguoi 
    from donhang 
    group by ma_nguoi_dung
) as bang_tam);

-- q12: tim don hang co gia tri lon nhat
select * 
from donhang 
order by tong_tien desc 
limit 1;

-- q13: danh muc co doanh thu cao nhat
select dm.ten_danh_muc, sum(ct.so_luong * ct.gia_luc_mua) as doanh_thu 
from danhmuc dm 
join sanpham sp 
	on dm.ma_danh_muc = sp.ma_danh_muc 
join chitietdonhang ct 
	on sp.ma_san_pham = ct.ma_san_pham 
group by dm.ten_danh_muc 
order by doanh_thu desc 
limit 1;

-- q14: top 3 san pham ban chay nhat
select ma_san_pham, sum(so_luong) as tong_qty 
from chitietdonhang 
group by ma_san_pham 
order by tong_qty desc, ma_san_pham asc 
limit 3;

-- q15: nguoi dung chua tung dat don hang nao
select * 
from nguoidung 
where ma_nguoi_dung not in (select distinct ma_nguoi_dung from donhang);