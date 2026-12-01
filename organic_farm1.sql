-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Máy chủ: 127.0.0.1
-- Thời gian đã tạo: Th12 01, 2026 lúc 01:09 AM
-- Phiên bản máy phục vụ: 10.4.32-MariaDB
-- Phiên bản PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Cơ sở dữ liệu: `organic_farm1`
--

DELIMITER $$
--
-- Các hàm
--
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_gia_ban_hien_tai` (`p_ma_san_pham` BIGINT UNSIGNED) RETURNS DECIMAL(12,2) READS SQL DATA BEGIN
                DECLARE v_gia_flash DECIMAL(12,2) DEFAULT NULL;
                DECLARE v_gia_goc DECIMAL(12,2) DEFAULT 0.00;

                SELECT MIN(ctfs.Gia_giam)
                INTO v_gia_flash
                FROM chi_tiet_flash_sale ctfs
                INNER JOIN chuong_trinh_flash_sale fs ON fs.Ma_flash_sale = ctfs.Ma_flash_sale
                INNER JOIN lo_hang lh ON lh.Ma_lo_hang = ctfs.Ma_lo_hang
                INNER JOIN lo_canh_tac lct ON lct.Ma_lo_canh_tac = lh.Ma_lo_canh_tac
                WHERE lct.Ma_san_pham = p_ma_san_pham
                  AND fs.Trang_thai = 'Dang_dien_ra'
                  AND NOW() BETWEEN fs.Thoi_gian_bat_dau AND fs.Thoi_gian_ket_thuc
                  AND ctfs.So_luong_da_ban < ctfs.So_luong_gioi_han
                  AND lh.Trang_thai IN ('Con_hang', 'Sap_het_han')
                  AND lh.So_luong_con_lai > 0;

                IF v_gia_flash IS NOT NULL THEN
                    RETURN v_gia_flash;
                END IF;

                SELECT COALESCE(Gia_ban, 0.00)
                INTO v_gia_goc
                FROM san_pham
                WHERE Ma_san_pham = p_ma_san_pham
                LIMIT 1;

                RETURN v_gia_goc;
            END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `fn_tinh_phi_van_chuyen` (`p_khoang_cach_km` DECIMAL(8,2), `p_don_gia_km` DECIMAL(12,2)) RETURNS DECIMAL(12,2) DETERMINISTIC BEGIN
                IF p_khoang_cach_km <= 0 OR p_don_gia_km <= 0 THEN
                    RETURN 0.00;
                END IF;

                RETURN ROUND(p_khoang_cach_km * p_don_gia_km, 0);
            END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `fn_tong_diem_nguoi_dung` (`p_ma_nguoi_dung` BIGINT UNSIGNED) RETURNS INT(11) READS SQL DATA BEGIN
                DECLARE v_tong_diem INT DEFAULT 0;

                SELECT COALESCE(SUM(So_diem), 0)
                INTO v_tong_diem
                FROM diem_tich_luy
                WHERE Ma_nguoi_dung = p_ma_nguoi_dung;

                RETURN v_tong_diem;
            END$$

CREATE DEFINER=`root`@`localhost` FUNCTION `fn_ton_kho_kha_dung` (`p_ma_san_pham` BIGINT UNSIGNED) RETURNS DECIMAL(10,2) READS SQL DATA BEGIN
                DECLARE v_tong_ton DECIMAL(10,2) DEFAULT 0.00;

                SELECT COALESCE(SUM(lh.So_luong_con_lai), 0.00)
                INTO v_tong_ton
                FROM lo_hang lh
                INNER JOIN lo_canh_tac lct ON lct.Ma_lo_canh_tac = lh.Ma_lo_canh_tac
                WHERE lct.Ma_san_pham = p_ma_san_pham
                  AND lh.Trang_thai IN ('Con_hang', 'Sap_het_han')
                  AND lh.Han_su_dung >= CURDATE()
                  AND lh.So_luong_con_lai > 0;

                RETURN v_tong_ton;
            END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `bien_dong_kho`
--

CREATE TABLE `bien_dong_kho` (
  `Ma_bien_dong` bigint(20) UNSIGNED NOT NULL,
  `Ma_lo_hang` bigint(20) UNSIGNED NOT NULL,
  `Ma_nhan_vien` bigint(20) UNSIGNED NOT NULL,
  `Loai_bien_dong` enum('Hao_hut','Xuat_huy','Dieu_chinh') NOT NULL,
  `So_luong` decimal(10,2) NOT NULL,
  `Ly_do` varchar(255) NOT NULL,
  `Ngay_ghi_nhan` datetime NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `bien_dong_kho`
--

INSERT INTO `bien_dong_kho` (`Ma_bien_dong`, `Ma_lo_hang`, `Ma_nhan_vien`, `Loai_bien_dong`, `So_luong`, `Ly_do`, `Ngay_ghi_nhan`, `created_at`, `updated_at`) VALUES
(1, 1, 3, 'Hao_hut', 3.00, 'Dập lá ngoài trong quá trình sơ chế phân loại', '2026-11-11 09:00:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 4, 3, 'Xuat_huy', 2.00, 'Hư hỏng do ẩm mốc cục bộ 2 bó cải', '2026-11-13 08:30:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 14, 4, 'Xuat_huy', 10.00, 'Hỏng, dập nát trong quá trình lưu kho', '2026-11-21 09:20:30', '2026-11-21 02:20:30', '2026-11-21 02:20:30'),
(4, 14, 3, 'Xuat_huy', 60.00, 'Đã hết hạn', '2026-11-24 12:43:01', '2026-11-24 05:43:01', '2026-11-24 05:43:01'),
(5, 12, 3, 'Hao_hut', 20.00, 'Hư hỏng', '2026-11-24 13:45:12', '2026-11-24 06:45:12', '2026-11-24 06:45:12'),
(6, 12, 3, 'Xuat_huy', 20.00, 'Hỏng, dập nát trong quá trình lưu kho', '2026-11-24 14:30:55', '2026-11-24 07:30:55', '2026-11-24 07:30:55'),
(7, 19, 3, 'Xuat_huy', 20.00, 'Huy lo kiem thu Postman', '2026-11-26 22:49:46', '2026-11-26 15:49:46', '2026-11-26 15:49:46'),
(8, 5, 4, 'Xuat_huy', 195.00, 'Tự động xuất hủy do quá hạn sử dụng (2026-11-25)', '2026-11-28 08:00:01', '2026-11-28 01:00:01', '2026-11-28 01:00:01'),
(9, 7, 3, 'Xuat_huy', 104.00, 'Tự động xuất hủy do quá hạn sử dụng (2026-11-26)', '2026-11-28 08:00:01', '2026-11-28 01:00:01', '2026-11-28 01:00:01'),
(10, 8, 3, 'Xuat_huy', 125.00, 'Tự động xuất hủy do quá hạn sử dụng (2026-11-27)', '2026-11-28 08:00:01', '2026-11-28 01:00:01', '2026-11-28 01:00:01'),
(11, 9, 4, 'Xuat_huy', 132.00, 'Tự động xuất hủy do quá hạn sử dụng (2026-11-26)', '2026-11-28 08:00:01', '2026-11-28 01:00:01', '2026-11-28 01:00:01'),
(12, 12, 4, 'Xuat_huy', 18.00, 'Tự động xuất hủy do quá hạn sử dụng (2026-11-25)', '2026-11-28 08:00:01', '2026-11-28 01:00:01', '2026-11-28 01:00:01'),
(13, 13, 4, 'Xuat_huy', 87.00, 'Tự động xuất hủy do quá hạn sử dụng (2026-11-25)', '2026-11-28 08:00:01', '2026-11-28 01:00:01', '2026-11-28 01:00:01');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `cache`
--

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('laravel-cache-admin_dashboard_metrics', 'a:3:{s:7:\"revenue\";a:3:{s:5:\"total\";d:351000;s:12:\"orders_count\";i:4;s:16:\"orders_by_status\";a:2:{s:9:\"Dang_giao\";i:1;s:10:\"Hoan_thanh\";i:3;}}s:4:\"farm\";a:4:{s:14:\"active_seasons\";i:3;s:11:\"total_plots\";i:5;s:12:\"active_plots\";i:1;s:15:\"harvested_plots\";i:4;}s:5:\"users\";a:2:{s:5:\"total\";i:6;s:6:\"active\";i:6;}}', 1795005628),
('laravel-cache-admin@gamil.com|127.0.0.1', 'i:1;', 1795329447),
('laravel-cache-admin@gamil.com|127.0.0.1:timer', 'i:1795329447;', 1795329447),
('laravel-cache-admin@nongsansach.vn|127.0.0.1', 'i:2;', 1795758442),
('laravel-cache-admin@nongsansach.vn|127.0.0.1:timer', 'i:1795758442;', 1795758442),
('laravel-cache-farm_active_products', 'O:29:\"Illuminate\\Support\\Collection\":2:{s:8:\"\0*\0items\";a:16:{i:0;a:5:{s:2:\"id\";i:16;s:4:\"name\";s:19:\"Bạc hà hữu cơ\";s:4:\"unit\";s:8:\"bó 150g\";s:5:\"price\";d:18000;s:5:\"image\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/e2640e6d-3bd2-44e4-9815-66825acd2c36.webp\";}i:1;a:5:{s:2:\"id\";i:11;s:4:\"name\";s:26:\"Bí đỏ Nhật hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:52000;s:5:\"image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/b5acc76f-85c0-4c44-9fd9-2ef9eaeb1465.jpg\";}i:2;a:5:{s:2:\"id\";i:2;s:4:\"name\";s:23:\"Cà chua Beef hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:45000;s:5:\"image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/cdbf3d1d-6943-4d85-8e8f-f04e99afdcdb.jpg\";}i:3;a:5:{s:2:\"id\";i:14;s:4:\"name\";s:28:\"Cà chua bi mật nhà màng\";s:4:\"unit\";s:10:\"hộp 500g\";s:5:\"price\";d:58000;s:5:\"image\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/b040169b-0bfd-4792-9b4e-9f9e5e1db9d4.webp\";}i:4;a:5:{s:2:\"id\";i:5;s:4:\"name\";s:24:\"Cà rốt Baby hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:38000;s:5:\"image\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/559887d9-b82f-4847-934f-0a16e95daddf.webp\";}i:5;a:5:{s:2:\"id\";i:3;s:4:\"name\";s:19:\"Cải bó xôi Baby\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:40000;s:5:\"image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/1808fd12-b9f9-4f61-af34-78a54dad6f5c.jpg\";}i:6;a:5:{s:2:\"id\";i:7;s:4:\"name\";s:20:\"Cải Kale hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:65000;s:5:\"image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/03695ccf-d39e-42bf-9803-90e72875ab2e.jpg\";}i:7;a:5:{s:2:\"id\";i:9;s:4:\"name\";s:22:\"Cải ngọt hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:28000;s:5:\"image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/401f83f3-483b-4cf9-8bb7-8465fffe722a.jpg\";}i:8;a:5:{s:2:\"id\";i:13;s:4:\"name\";s:35:\"Dâu tây giống Nhật nhà màng\";s:4:\"unit\";s:10:\"hộp 500g\";s:5:\"price\";d:145000;s:5:\"image\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/686afb5e-e6da-4aee-8b66-6b5246b245ce.webp\";}i:9;a:5:{s:2:\"id\";i:10;s:4:\"name\";s:24:\"Dưa leo Baby nhà màng\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:42000;s:5:\"image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/0a323901-2545-48db-abe6-a4cf0d02e0bf.jpg\";}i:10;a:5:{s:2:\"id\";i:4;s:4:\"name\";s:28:\"Dưa lưới Taki nhà màng\";s:4:\"unit\";s:12:\"quả ~1.5kg\";s:5:\"price\";d:120000;s:5:\"image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/2d53e599-ed70-4d46-b058-ec63349d9627.jpg\";}i:11;a:5:{s:2:\"id\";i:15;s:4:\"name\";s:19:\"Hành lá hữu cơ\";s:4:\"unit\";s:8:\"bó 200g\";s:5:\"price\";d:16000;s:5:\"image\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/ddf149be-77bc-4fc9-8c6d-912aefcd06d6.webp\";}i:12;a:5:{s:2:\"id\";i:6;s:4:\"name\";s:21:\"Húng quế hữu cơ\";s:4:\"unit\";s:8:\"bó 200g\";s:5:\"price\";d:15000;s:5:\"image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/9e130096-0c2a-429b-aa6f-90c3f33bb764.jpg\";}i:13;a:5:{s:2:\"id\";i:12;s:4:\"name\";s:27:\"Khoai lang mật Đà Lạt\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:48000;s:5:\"image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/502e9bb4-84ae-4f5c-a8ad-14664240e569.jpg\";}i:14;a:5:{s:2:\"id\";i:8;s:4:\"name\";s:29:\"Rau muống nước hữu cơ\";s:4:\"unit\";s:8:\"bó 500g\";s:5:\"price\";d:22000;s:5:\"image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/7c7f9e97-e823-4a43-9906-7b02182b8e17.jpg\";}i:15;a:5:{s:2:\"id\";i:1;s:4:\"name\";s:27:\"Xà lách Romaine hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:35000;s:5:\"image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/4810c51d-5528-4954-b92f-907ecbeebdfe.jpg\";}}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795833447),
('laravel-cache-farm_info_singleton', 'a:5:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";s:8:\"latitude\";d:10.7717187;s:9:\"longitude\";d:106.7013128;}', 1795831050),
('laravel-cache-farm_logs_plot_10', 'O:39:\"Illuminate\\Database\\Eloquent\\Collection\":2:{s:8:\"\0*\0items\";a:0:{}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795502576),
('laravel-cache-farm_logs_plot_11', 'O:39:\"Illuminate\\Database\\Eloquent\\Collection\":2:{s:8:\"\0*\0items\";a:0:{}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795502575),
('laravel-cache-farm_logs_plot_12', 'O:39:\"Illuminate\\Database\\Eloquent\\Collection\":2:{s:8:\"\0*\0items\";a:0:{}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795500546),
('laravel-cache-farm_logs_plot_13', 'O:39:\"Illuminate\\Database\\Eloquent\\Collection\":2:{s:8:\"\0*\0items\";a:0:{}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795502574),
('laravel-cache-farm_logs_plot_2', 'O:29:\"Illuminate\\Support\\Collection\":2:{s:8:\"\0*\0items\";a:2:{i:0;a:17:{s:2:\"id\";i:6;s:7:\"plot_id\";i:2;s:9:\"plot_name\";s:23:\"Lô A02 - Cà chua Beef\";s:10:\"product_id\";i:2;s:12:\"product_name\";s:23:\"Cà chua Beef hữu cơ\";s:12:\"product_unit\";s:2:\"kg\";s:11:\"season_name\";s:39:\"Vụ Thu Đông 2026 - Khu Nhà Màng A\";s:9:\"has_batch\";b:1;s:8:\"batch_id\";i:3;s:8:\"staff_id\";i:4;s:10:\"staff_name\";s:39:\"Phạm Hoàng Kỹ Thuật (Farm Staff)\";s:13:\"activity_type\";s:9:\"Thu_hoach\";s:14:\"activity_label\";s:23:\"Thu hoạch nông sản\";s:11:\"action_time\";s:19:\"2026-11-11 06:00:00\";s:7:\"content\";s:57:\"Thu hoạch 120 kg cà chua Beef chín đỏ tự nhiên.\";s:5:\"media\";O:29:\"Illuminate\\Support\\Collection\":2:{s:8:\"\0*\0items\";a:1:{i:0;a:4:{s:2:\"id\";i:5;s:4:\"type\";s:8:\"Hinh_anh\";s:3:\"url\";s:32:\"/uploads/logs/lo_a02_ca_chua.jpg\";s:4:\"note\";s:39:\"Cà chua Beef thu hoạch tại vườn\";}}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}s:10:\"created_at\";s:27:\"2026-11-17T13:54:30.000000Z\";}i:1;a:17:{s:2:\"id\";i:5;s:7:\"plot_id\";i:2;s:9:\"plot_name\";s:23:\"Lô A02 - Cà chua Beef\";s:10:\"product_id\";i:2;s:12:\"product_name\";s:23:\"Cà chua Beef hữu cơ\";s:12:\"product_unit\";s:2:\"kg\";s:11:\"season_name\";s:39:\"Vụ Thu Đông 2026 - Khu Nhà Màng A\";s:9:\"has_batch\";b:1;s:8:\"batch_id\";i:3;s:8:\"staff_id\";i:4;s:10:\"staff_name\";s:39:\"Phạm Hoàng Kỹ Thuật (Farm Staff)\";s:13:\"activity_type\";s:8:\"Bon_phan\";s:14:\"activity_label\";s:20:\"Bón phân hữu cơ\";s:11:\"action_time\";s:19:\"2026-10-10 09:00:00\";s:7:\"content\";s:86:\"Bón phân hữu cơ vi sinh kết hợp chế phẩm nấm đối kháng Trichoderma.\";s:5:\"media\";O:39:\"Illuminate\\Database\\Eloquent\\Collection\":2:{s:8:\"\0*\0items\";a:0:{}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}s:10:\"created_at\";s:27:\"2026-11-17T13:54:30.000000Z\";}}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795833285),
('laravel-cache-farm_logs_plot_3', 'O:39:\"Illuminate\\Database\\Eloquent\\Collection\":2:{s:8:\"\0*\0items\";a:0:{}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795833283),
('laravel-cache-farm_logs_plot_4', 'O:39:\"Illuminate\\Database\\Eloquent\\Collection\":2:{s:8:\"\0*\0items\";a:0:{}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795833282),
('laravel-cache-farm_logs_plot_5', 'O:39:\"Illuminate\\Database\\Eloquent\\Collection\":2:{s:8:\"\0*\0items\";a:0:{}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795833273),
('laravel-cache-farm_logs_plot_6', 'O:39:\"Illuminate\\Database\\Eloquent\\Collection\":2:{s:8:\"\0*\0items\";a:0:{}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795503404),
('laravel-cache-farm_logs_plot_8', 'O:39:\"Illuminate\\Database\\Eloquent\\Collection\":2:{s:8:\"\0*\0items\";a:0:{}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795502643),
('laravel-cache-farm_seasons_all', 'O:29:\"Illuminate\\Support\\Collection\":2:{s:8:\"\0*\0items\";a:3:{i:0;a:12:{s:2:\"id\";i:4;s:7:\"farm_id\";i:1;s:4:\"name\";s:9:\"thu xuân\";s:10:\"start_date\";s:10:\"2026-11-11\";s:8:\"end_date\";s:10:\"2026-12-30\";s:6:\"status\";s:12:\"Dang_dien_ra\";s:11:\"total_plots\";i:0;s:18:\"active_plots_count\";i:0;s:21:\"harvested_plots_count\";i:0;s:13:\"total_area_m2\";d:0;s:5:\"plots\";O:39:\"Illuminate\\Database\\Eloquent\\Collection\":2:{s:8:\"\0*\0items\";a:0:{}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}s:10:\"created_at\";s:27:\"2026-11-18T08:02:06.000000Z\";}i:1;a:12:{s:2:\"id\";i:2;s:7:\"farm_id\";i:1;s:4:\"name\";s:48:\"Vụ Đông Xuân 2026 - Khu Vườn Hữu Cơ B\";s:10:\"start_date\";s:10:\"2026-10-15\";s:8:\"end_date\";s:10:\"2027-02-15\";s:6:\"status\";s:12:\"Dang_dien_ra\";s:11:\"total_plots\";i:9;s:18:\"active_plots_count\";i:0;s:21:\"harvested_plots_count\";i:9;s:13:\"total_area_m2\";d:8183;s:5:\"plots\";O:29:\"Illuminate\\Support\\Collection\":2:{s:8:\"\0*\0items\";a:9:{i:0;a:11:{s:2:\"id\";i:5;s:9:\"season_id\";i:2;s:10:\"product_id\";i:7;s:12:\"product_name\";s:20:\"Cải Kale hữu cơ\";s:12:\"product_unit\";s:2:\"kg\";s:13:\"product_image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/03695ccf-d39e-42bf-9803-90e72875ab2e.jpg\";s:9:\"plot_name\";s:30:\"Lô B01 - Cải Kale hữu cơ\";s:7:\"area_m2\";d:900;s:13:\"planting_date\";s:10:\"2026-10-18\";s:6:\"status\";s:12:\"Da_thu_hoach\";s:15:\"latest_activity\";N;}i:1;a:11:{s:2:\"id\";i:6;s:9:\"season_id\";i:2;s:10:\"product_id\";i:8;s:12:\"product_name\";s:29:\"Rau muống nước hữu cơ\";s:12:\"product_unit\";s:8:\"bó 500g\";s:13:\"product_image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/7c7f9e97-e823-4a43-9906-7b02182b8e17.jpg\";s:9:\"plot_name\";s:39:\"Lô B02 - Rau muống nước hữu cơ\";s:7:\"area_m2\";d:700;s:13:\"planting_date\";s:10:\"2026-10-20\";s:6:\"status\";s:12:\"Da_thu_hoach\";s:15:\"latest_activity\";N;}i:2;a:11:{s:2:\"id\";i:7;s:9:\"season_id\";i:2;s:10:\"product_id\";i:5;s:12:\"product_name\";s:24:\"Cà rốt Baby hữu cơ\";s:12:\"product_unit\";s:2:\"kg\";s:13:\"product_image\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/559887d9-b82f-4847-934f-0a16e95daddf.webp\";s:9:\"plot_name\";s:10:\"eeeeeeeeee\";s:7:\"area_m2\";d:333;s:13:\"planting_date\";s:10:\"2026-11-16\";s:6:\"status\";s:12:\"Da_thu_hoach\";s:15:\"latest_activity\";a:3:{s:4:\"type\";s:9:\"Thu_hoach\";s:4:\"date\";s:16:\"2026-11-24 13:56\";s:4:\"note\";s:30:\"Thu hoạch lứa đầu tiên\";}}i:3;a:11:{s:2:\"id\";i:8;s:9:\"season_id\";i:2;s:10:\"product_id\";i:10;s:12:\"product_name\";s:24:\"Dưa leo Baby nhà màng\";s:12:\"product_unit\";s:2:\"kg\";s:13:\"product_image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/0a323901-2545-48db-abe6-a4cf0d02e0bf.jpg\";s:9:\"plot_name\";s:34:\"Lô B04 - Dưa leo Baby nhà màng\";s:7:\"area_m2\";d:1100;s:13:\"planting_date\";s:10:\"2026-10-10\";s:6:\"status\";s:12:\"Da_thu_hoach\";s:15:\"latest_activity\";N;}i:4;a:11:{s:2:\"id\";i:9;s:9:\"season_id\";i:2;s:10:\"product_id\";i:11;s:12:\"product_name\";s:26:\"Bí đỏ Nhật hữu cơ\";s:12:\"product_unit\";s:2:\"kg\";s:13:\"product_image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/b5acc76f-85c0-4c44-9fd9-2ef9eaeb1465.jpg\";s:9:\"plot_name\";s:36:\"Lô B05 - Bí đỏ Nhật hữu cơ\";s:7:\"area_m2\";d:1400;s:13:\"planting_date\";s:10:\"2026-09-18\";s:6:\"status\";s:12:\"Da_thu_hoach\";s:15:\"latest_activity\";N;}i:5;a:11:{s:2:\"id\";i:10;s:9:\"season_id\";i:2;s:10:\"product_id\";i:12;s:12:\"product_name\";s:27:\"Khoai lang mật Đà Lạt\";s:12:\"product_unit\";s:2:\"kg\";s:13:\"product_image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/502e9bb4-84ae-4f5c-a8ad-14664240e569.jpg\";s:9:\"plot_name\";s:37:\"Lô B06 - Khoai lang mật Đà Lạt\";s:7:\"area_m2\";d:1300;s:13:\"planting_date\";s:10:\"2026-09-15\";s:6:\"status\";s:12:\"Da_thu_hoach\";s:15:\"latest_activity\";N;}i:6;a:11:{s:2:\"id\";i:11;s:9:\"season_id\";i:2;s:10:\"product_id\";i:13;s:12:\"product_name\";s:35:\"Dâu tây giống Nhật nhà màng\";s:12:\"product_unit\";s:10:\"hộp 500g\";s:13:\"product_image\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/686afb5e-e6da-4aee-8b66-6b5246b245ce.webp\";s:9:\"plot_name\";s:34:\"Lô B07 - Dâu tây giống Nhật\";s:7:\"area_m2\";d:950;s:13:\"planting_date\";s:10:\"2026-09-22\";s:6:\"status\";s:12:\"Da_thu_hoach\";s:15:\"latest_activity\";N;}i:7;a:11:{s:2:\"id\";i:12;s:9:\"season_id\";i:2;s:10:\"product_id\";i:14;s:12:\"product_name\";s:28:\"Cà chua bi mật nhà màng\";s:12:\"product_unit\";s:10:\"hộp 500g\";s:13:\"product_image\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/b040169b-0bfd-4792-9b4e-9f9e5e1db9d4.webp\";s:9:\"plot_name\";s:27:\"Lô B08 - Cà chua bi mật\";s:7:\"area_m2\";d:1000;s:13:\"planting_date\";s:10:\"2026-10-05\";s:6:\"status\";s:12:\"Da_thu_hoach\";s:15:\"latest_activity\";N;}i:8;a:11:{s:2:\"id\";i:13;s:9:\"season_id\";i:2;s:10:\"product_id\";i:15;s:12:\"product_name\";s:19:\"Hành lá hữu cơ\";s:12:\"product_unit\";s:8:\"bó 200g\";s:13:\"product_image\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/ddf149be-77bc-4fc9-8c6d-912aefcd06d6.webp\";s:9:\"plot_name\";s:29:\"Lô B09 - Hành lá hữu cơ\";s:7:\"area_m2\";d:500;s:13:\"planting_date\";s:10:\"2026-10-24\";s:6:\"status\";s:12:\"Da_thu_hoach\";s:15:\"latest_activity\";N;}}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}s:10:\"created_at\";s:27:\"2026-11-17T13:54:30.000000Z\";}i:2;a:12:{s:2:\"id\";i:1;s:7:\"farm_id\";i:1;s:4:\"name\";s:39:\"Vụ Thu Đông 2026 - Khu Nhà Màng A\";s:10:\"start_date\";s:10:\"2026-09-15\";s:8:\"end_date\";s:10:\"2026-12-30\";s:6:\"status\";s:11:\"Da_ket_thuc\";s:11:\"total_plots\";i:4;s:18:\"active_plots_count\";i:0;s:21:\"harvested_plots_count\";i:4;s:13:\"total_area_m2\";d:4500;s:5:\"plots\";O:29:\"Illuminate\\Support\\Collection\":2:{s:8:\"\0*\0items\";a:4:{i:0;a:11:{s:2:\"id\";i:1;s:9:\"season_id\";i:1;s:10:\"product_id\";i:1;s:12:\"product_name\";s:27:\"Xà lách Romaine hữu cơ\";s:12:\"product_unit\";s:2:\"kg\";s:13:\"product_image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/4810c51d-5528-4954-b92f-907ecbeebdfe.jpg\";s:9:\"plot_name\";s:27:\"Lô A01 - Xà lách Romaine\";s:7:\"area_m2\";d:1200;s:13:\"planting_date\";s:10:\"2026-10-01\";s:6:\"status\";s:12:\"Da_thu_hoach\";s:15:\"latest_activity\";a:3:{s:4:\"type\";s:9:\"Tuoi_tieu\";s:4:\"date\";s:16:\"2026-11-18 15:49\";s:4:\"note\";s:15:\"sssssssssssssss\";}}i:1;a:11:{s:2:\"id\";i:2;s:9:\"season_id\";i:1;s:10:\"product_id\";i:2;s:12:\"product_name\";s:23:\"Cà chua Beef hữu cơ\";s:12:\"product_unit\";s:2:\"kg\";s:13:\"product_image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/cdbf3d1d-6943-4d85-8e8f-f04e99afdcdb.jpg\";s:9:\"plot_name\";s:23:\"Lô A02 - Cà chua Beef\";s:7:\"area_m2\";d:1500;s:13:\"planting_date\";s:10:\"2026-09-20\";s:6:\"status\";s:12:\"Da_thu_hoach\";s:15:\"latest_activity\";a:3:{s:4:\"type\";s:9:\"Thu_hoach\";s:4:\"date\";s:16:\"2026-11-11 06:00\";s:4:\"note\";s:57:\"Thu hoạch 120 kg cà chua Beef chín đỏ tự nhiên.\";}}i:2;a:11:{s:2:\"id\";i:3;s:9:\"season_id\";i:1;s:10:\"product_id\";i:3;s:12:\"product_name\";s:19:\"Cải bó xôi Baby\";s:12:\"product_unit\";s:2:\"kg\";s:13:\"product_image\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/1808fd12-b9f9-4f61-af34-78a54dad6f5c.jpg\";s:9:\"plot_name\";s:29:\"Lô A03 - Cải bó xôi Baby\";s:7:\"area_m2\";d:800;s:13:\"planting_date\";s:10:\"2026-10-12\";s:6:\"status\";s:12:\"Da_thu_hoach\";s:15:\"latest_activity\";N;}i:3;a:11:{s:2:\"id\";i:4;s:9:\"season_id\";i:1;s:10:\"product_id\";i:5;s:12:\"product_name\";s:24:\"Cà rốt Baby hữu cơ\";s:12:\"product_unit\";s:2:\"kg\";s:13:\"product_image\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/559887d9-b82f-4847-934f-0a16e95daddf.webp\";s:9:\"plot_name\";s:24:\"Lô A04 - Cà rốt Baby\";s:7:\"area_m2\";d:1000;s:13:\"planting_date\";s:10:\"2026-09-25\";s:6:\"status\";s:12:\"Da_thu_hoach\";s:15:\"latest_activity\";N;}}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}s:10:\"created_at\";s:27:\"2026-11-17T13:54:30.000000Z\";}}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795833199),
('laravel-cache-khleson93231@gmail.com|127.0.0.1', 'i:1;', 1794989618),
('laravel-cache-khleson93231@gmail.com|127.0.0.1:timer', 'i:1794989618;', 1794989618),
('laravel-cache-ngocanh.khach@gmail.com|127.0.0.1', 'i:2;', 1795709259),
('laravel-cache-ngocanh.khach@gmail.com|127.0.0.1:timer', 'i:1795709259;', 1795709259),
('laravel-cache-public_brand_story_v1', 'a:3:{s:5:\"farms\";a:1:{i:0;a:6:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";s:11:\"brand_story\";s:650:\"Khởi nguồn từ mong muốn mang nông sản sạch, tươi ngon trọn vẹn dưỡng chất từ trang trại đến gian bếp mỗi gia đình trong thời gian ngắn nhất sau khi thu hoạch.\r\nĐược xây dựng từ niềm đam mê làm nông bền vững, chúng tôi kết nối trực tiếp vùng canh tác xanh với bữa ăn hằng ngày, giữ trọn vị tự nhiên và sự an tâm cho người tiêu dùng.\r\nMỗi bó rau, trái ngọt đều mang theo tâm huyết của người trồng, rút ngắn hành trình từ lúc hái xuống đến khi lên mâm để bữa cơm gia đình luôn tươi mới và lành mạnh.\";s:18:\"farming_philosophy\";s:243:\"Canh tác thuận tự nhiên: Không thuốc bảo vệ thực vật hóa học, không phân bón hóa học, không chất kích thích sinh trưởng, không giống biến đổi gen, không chất bảo quản, không thuốc trừ cỏ.\";s:16:\"capacity_profile\";s:216:\"Vùng trồng rộng 8 ha ứng dụng nhà màng và tưới nhỏ giọt tự động, quy trình sản xuất được kiểm soát chặt chẽ và truy xuất nguồn gốc rõ ràng theo từng lô thu hoạch.\";}}s:14:\"certifications\";a:1:{i:0;s:7:\"VietGAP\";}s:7:\"contact\";a:3:{s:7:\"hotline\";s:9:\"1900 6868\";s:13:\"working_hours\";s:12:\"8:00 - 20:00\";s:5:\"email\";s:19:\"contact@xanhfarm.vn\";}}', 1795575888),
('laravel-cache-public_catalog_products_v2', 'O:29:\"Illuminate\\Support\\Collection\":2:{s:8:\"\0*\0items\";a:16:{i:0;a:26:{s:2:\"id\";i:16;s:4:\"name\";s:19:\"Bạc hà hữu cơ\";s:11:\"description\";s:79:\"Lá bạc hà tươi mát giàu tinh dầu, thích hợp pha trà và nấu ăn\";s:4:\"unit\";s:8:\"bó 150g\";s:5:\"price\";d:18000;s:15:\"effective_price\";d:18000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/e2640e6d-3bd2-44e4-9815-66825acd2c36.webp\";s:6:\"images\";a:1:{i:0;s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/e2640e6d-3bd2-44e4-9815-66825acd2c36.webp\";}s:17:\"reward_point_rate\";d:1;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:0;s:8:\"batch_id\";N;s:8:\"category\";a:3:{s:2:\"id\";i:4;s:4:\"name\";s:27:\"Rau gia vị & Thảo mộc\";s:11:\"description\";s:72:\"Rau thơm, thảo mộc hữu cơ không thuốc bảo vệ thực vật\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:0;s:8:\"in_stock\";b:0;s:20:\"active_batches_count\";i:0;s:19:\"nearest_expiry_date\";N;s:19:\"latest_harvest_date\";N;s:13:\"trace_qr_code\";N;s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-18T13:00:07.000000Z\";}i:1;a:26:{s:2:\"id\";i:15;s:4:\"name\";s:19:\"Hành lá hữu cơ\";s:11:\"description\";s:62:\"Hành lá thơm nồng, trồng đất sạch xử lý vi sinh\";s:4:\"unit\";s:8:\"bó 200g\";s:5:\"price\";d:16000;s:15:\"effective_price\";d:16000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/ddf149be-77bc-4fc9-8c6d-912aefcd06d6.webp\";s:6:\"images\";a:1:{i:0;s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/ddf149be-77bc-4fc9-8c6d-912aefcd06d6.webp\";}s:17:\"reward_point_rate\";d:1;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:1.01;s:8:\"batch_id\";N;s:8:\"category\";a:3:{s:2:\"id\";i:4;s:4:\"name\";s:27:\"Rau gia vị & Thảo mộc\";s:11:\"description\";s:72:\"Rau thơm, thảo mộc hữu cơ không thuốc bảo vệ thực vật\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:0;s:8:\"in_stock\";b:0;s:20:\"active_batches_count\";i:0;s:19:\"nearest_expiry_date\";N;s:19:\"latest_harvest_date\";N;s:13:\"trace_qr_code\";s:17:\"QR-LH20261117-B09\";s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-18T13:00:07.000000Z\";}i:2;a:26:{s:2:\"id\";i:14;s:4:\"name\";s:28:\"Cà chua bi mật nhà màng\";s:11:\"description\";s:814:\"Cà chua bi, hay còn gọi là cà chua cherry, là một loại rau ăn quả phổ biến và có giá trị dinh dưỡng cao. Trong những năm gần đây, mô hình trồng cà chua bi trong nhà màng đã trở thành xu hướng được nhiều nông dân áp dụng nhờ vào khả năng kiểm soát môi trường, giảm sâu bệnh và tăng năng suất. Cà chua bi được trồng trên giá thể như mụn dừa, tro trấu và phân trùn quế, với hệ thống tưới nhỏ giọt cung cấp nước và phân bón đồng thời. Mô hình này không chỉ cải thiện năng suất cây trồng gấp 1,5 – 2 lần so với truyền thống mà còn đảm bảo sản phẩm an toàn, góp phần phát triển nền nông nghiệp bền vững và hiệu quả kinh tế cao.\";s:4:\"unit\";s:10:\"hộp 500g\";s:5:\"price\";d:58000;s:15:\"effective_price\";d:58000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/b040169b-0bfd-4792-9b4e-9f9e5e1db9d4.webp\";s:6:\"images\";a:1:{i:0;s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/b040169b-0bfd-4792-9b4e-9f9e5e1db9d4.webp\";}s:17:\"reward_point_rate\";d:2;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:11;s:8:\"batch_id\";N;s:8:\"category\";a:3:{s:2:\"id\";i:3;s:4:\"name\";s:21:\"Trái cây nhà màng\";s:11:\"description\";s:73:\"Trái cây canh tác công nghệ cao, thu hoạch chín cây tự nhiên\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:0;s:8:\"in_stock\";b:0;s:20:\"active_batches_count\";i:0;s:19:\"nearest_expiry_date\";N;s:19:\"latest_harvest_date\";N;s:13:\"trace_qr_code\";s:17:\"QR-LH20261116-B08\";s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-18T13:00:07.000000Z\";}i:3;a:26:{s:2:\"id\";i:13;s:4:\"name\";s:35:\"Dâu tây giống Nhật nhà màng\";s:11:\"description\";s:78:\"Dâu tây trồng giá thể công nghệ cao, trái đỏ mọng thơm ngọt\";s:4:\"unit\";s:10:\"hộp 500g\";s:5:\"price\";d:145000;s:15:\"effective_price\";d:145000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/686afb5e-e6da-4aee-8b66-6b5246b245ce.webp\";s:6:\"images\";a:1:{i:0;s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/686afb5e-e6da-4aee-8b66-6b5246b245ce.webp\";}s:17:\"reward_point_rate\";d:3;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:0;s:8:\"batch_id\";N;s:8:\"category\";a:3:{s:2:\"id\";i:3;s:4:\"name\";s:21:\"Trái cây nhà màng\";s:11:\"description\";s:73:\"Trái cây canh tác công nghệ cao, thu hoạch chín cây tự nhiên\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:0;s:8:\"in_stock\";b:0;s:20:\"active_batches_count\";i:0;s:19:\"nearest_expiry_date\";N;s:19:\"latest_harvest_date\";N;s:13:\"trace_qr_code\";s:17:\"QR-LH20261117-B07\";s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-18T13:00:07.000000Z\";}i:4;a:26:{s:2:\"id\";i:12;s:4:\"name\";s:27:\"Khoai lang mật Đà Lạt\";s:11:\"description\";s:75:\"Khoai lang ruột vàng dẻo thơm, nướng lên tươm mật tự nhiên\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:48000;s:15:\"effective_price\";d:48000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/502e9bb4-84ae-4f5c-a8ad-14664240e569.jpg\";s:6:\"images\";a:1:{i:0;s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/502e9bb4-84ae-4f5c-a8ad-14664240e569.jpg\";}s:17:\"reward_point_rate\";d:1.5;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:1;s:8:\"batch_id\";i:11;s:8:\"category\";a:3:{s:2:\"id\";i:2;s:4:\"name\";s:17:\"Củ quả sạch\";s:11:\"description\";s:74:\"Củ quả giàu dinh dưỡng trồng theo quy trình VietGAP / Hữu cơ\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:153;s:8:\"in_stock\";b:1;s:20:\"active_batches_count\";i:1;s:19:\"nearest_expiry_date\";s:10:\"2026-12-29\";s:19:\"latest_harvest_date\";s:10:\"2026-11-14\";s:13:\"trace_qr_code\";s:17:\"QR-LH20261114-B06\";s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-18T13:00:07.000000Z\";}i:5;a:26:{s:2:\"id\";i:11;s:4:\"name\";s:26:\"Bí đỏ Nhật hữu cơ\";s:11:\"description\";s:62:\"Bí đỏ thịt dẻo bùi ngọt đậm, giàu beta-carotene\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:52000;s:15:\"effective_price\";d:52000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/b5acc76f-85c0-4c44-9fd9-2ef9eaeb1465.jpg\";s:6:\"images\";a:1:{i:0;s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/b5acc76f-85c0-4c44-9fd9-2ef9eaeb1465.jpg\";}s:17:\"reward_point_rate\";d:1.5;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:0;s:8:\"batch_id\";i:10;s:8:\"category\";a:3:{s:2:\"id\";i:2;s:4:\"name\";s:17:\"Củ quả sạch\";s:11:\"description\";s:74:\"Củ quả giàu dinh dưỡng trồng theo quy trình VietGAP / Hữu cơ\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:175;s:8:\"in_stock\";b:1;s:20:\"active_batches_count\";i:1;s:19:\"nearest_expiry_date\";s:10:\"2026-12-24\";s:19:\"latest_harvest_date\";s:10:\"2026-11-14\";s:13:\"trace_qr_code\";s:17:\"QR-LH20261114-B05\";s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-18T13:00:07.000000Z\";}i:6;a:26:{s:2:\"id\";i:10;s:4:\"name\";s:24:\"Dưa leo Baby nhà màng\";s:11:\"description\";s:70:\"Dưa leo trái nhỏ giòn ngọt, ít hạt, ăn sống trực tiếp\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:42000;s:15:\"effective_price\";d:42000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/0a323901-2545-48db-abe6-a4cf0d02e0bf.jpg\";s:6:\"images\";a:1:{i:0;s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/0a323901-2545-48db-abe6-a4cf0d02e0bf.jpg\";}s:17:\"reward_point_rate\";d:1.5;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:0;s:8:\"batch_id\";N;s:8:\"category\";a:3:{s:2:\"id\";i:2;s:4:\"name\";s:17:\"Củ quả sạch\";s:11:\"description\";s:74:\"Củ quả giàu dinh dưỡng trồng theo quy trình VietGAP / Hữu cơ\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:0;s:8:\"in_stock\";b:0;s:20:\"active_batches_count\";i:0;s:19:\"nearest_expiry_date\";N;s:19:\"latest_harvest_date\";N;s:13:\"trace_qr_code\";s:17:\"QR-LH20261115-B04\";s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-18T13:00:07.000000Z\";}i:7;a:26:{s:2:\"id\";i:9;s:4:\"name\";s:22:\"Cải ngọt hữu cơ\";s:11:\"description\";s:58:\"Cải ngọt lá xanh mướt, vị thanh mát tự nhiên\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:28000;s:15:\"effective_price\";d:28000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/401f83f3-483b-4cf9-8bb7-8465fffe722a.jpg\";s:6:\"images\";a:1:{i:0;s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/401f83f3-483b-4cf9-8bb7-8465fffe722a.jpg\";}s:17:\"reward_point_rate\";d:1;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:0;s:8:\"batch_id\";N;s:8:\"category\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:21:\"Rau ăn lá hữu cơ\";s:11:\"description\";s:70:\"Các loại rau xanh thu hoạch trong ngày, tươi giòn tự nhiên\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:0;s:8:\"in_stock\";b:0;s:20:\"active_batches_count\";i:0;s:19:\"nearest_expiry_date\";N;s:19:\"latest_harvest_date\";N;s:13:\"trace_qr_code\";N;s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-18T13:00:07.000000Z\";}i:8;a:26:{s:2:\"id\";i:8;s:4:\"name\";s:29:\"Rau muống nước hữu cơ\";s:11:\"description\";s:70:\"Rau muống cọng giòn xanh non, canh tác sạch không hóa chất\";s:4:\"unit\";s:8:\"bó 500g\";s:5:\"price\";d:22000;s:15:\"effective_price\";d:22000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/7c7f9e97-e823-4a43-9906-7b02182b8e17.jpg\";s:6:\"images\";a:1:{i:0;s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/7c7f9e97-e823-4a43-9906-7b02182b8e17.jpg\";}s:17:\"reward_point_rate\";d:1;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:0;s:8:\"batch_id\";N;s:8:\"category\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:21:\"Rau ăn lá hữu cơ\";s:11:\"description\";s:70:\"Các loại rau xanh thu hoạch trong ngày, tươi giòn tự nhiên\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:0;s:8:\"in_stock\";b:0;s:20:\"active_batches_count\";i:0;s:19:\"nearest_expiry_date\";N;s:19:\"latest_harvest_date\";N;s:13:\"trace_qr_code\";s:17:\"QR-LH20261116-B02\";s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-18T13:00:07.000000Z\";}i:9;a:26:{s:2:\"id\";i:7;s:4:\"name\";s:20:\"Cải Kale hữu cơ\";s:11:\"description\";s:81:\"Cải xoăn Kale trồng nhà màng, giàu chất xơ và chất chống oxy hóa\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:65000;s:15:\"effective_price\";d:65000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/03695ccf-d39e-42bf-9803-90e72875ab2e.jpg\";s:6:\"images\";a:1:{i:0;s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/03695ccf-d39e-42bf-9803-90e72875ab2e.jpg\";}s:17:\"reward_point_rate\";d:2;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:0;s:8:\"batch_id\";i:6;s:8:\"category\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:21:\"Rau ăn lá hữu cơ\";s:11:\"description\";s:70:\"Các loại rau xanh thu hoạch trong ngày, tươi giòn tự nhiên\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:86;s:8:\"in_stock\";b:1;s:20:\"active_batches_count\";i:1;s:19:\"nearest_expiry_date\";s:10:\"2026-11-30\";s:19:\"latest_harvest_date\";s:10:\"2026-11-15\";s:13:\"trace_qr_code\";s:17:\"QR-LH20261115-B01\";s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-18T13:00:07.000000Z\";}i:10;a:26:{s:2:\"id\";i:6;s:4:\"name\";s:21:\"Húng quế hữu cơ\";s:11:\"description\";s:45:\"Rau thơm tinh dầu đậm, hái sáng sớm\";s:4:\"unit\";s:8:\"bó 200g\";s:5:\"price\";d:15000;s:15:\"effective_price\";d:15000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/9e130096-0c2a-429b-aa6f-90c3f33bb764.jpg\";s:6:\"images\";a:1:{i:0;s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/9e130096-0c2a-429b-aa6f-90c3f33bb764.jpg\";}s:17:\"reward_point_rate\";d:1;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:0;s:8:\"batch_id\";N;s:8:\"category\";a:3:{s:2:\"id\";i:4;s:4:\"name\";s:27:\"Rau gia vị & Thảo mộc\";s:11:\"description\";s:72:\"Rau thơm, thảo mộc hữu cơ không thuốc bảo vệ thực vật\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:0;s:8:\"in_stock\";b:0;s:20:\"active_batches_count\";i:0;s:19:\"nearest_expiry_date\";N;s:19:\"latest_harvest_date\";N;s:13:\"trace_qr_code\";N;s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-17T13:54:30.000000Z\";}i:11;a:26:{s:2:\"id\";i:5;s:4:\"name\";s:24:\"Cà rốt Baby hữu cơ\";s:11:\"description\";s:59:\"Cà rốt củ nhỏ ngọt tự nhiên, không hóa chất\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:38000;s:15:\"effective_price\";d:38000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/559887d9-b82f-4847-934f-0a16e95daddf.webp\";s:6:\"images\";a:1:{i:0;s:110:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/559887d9-b82f-4847-934f-0a16e95daddf.webp\";}s:17:\"reward_point_rate\";d:1;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:5;s:8:\"batch_id\";i:15;s:8:\"category\";a:3:{s:2:\"id\";i:2;s:4:\"name\";s:17:\"Củ quả sạch\";s:11:\"description\";s:74:\"Củ quả giàu dinh dưỡng trồng theo quy trình VietGAP / Hữu cơ\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:125;s:8:\"in_stock\";b:1;s:20:\"active_batches_count\";i:1;s:19:\"nearest_expiry_date\";s:10:\"2026-12-08\";s:19:\"latest_harvest_date\";s:10:\"2026-11-24\";s:13:\"trace_qr_code\";s:20:\"QR-LH20261124-P7-015\";s:14:\"certifications\";a:1:{i:0;a:7:{s:2:\"id\";i:12;s:4:\"name\";s:37:\"Chứng nhận VietGAP Trồng trọt\";s:8:\"standard\";s:7:\"VietGAP\";s:6:\"issuer\";s:30:\"Viện Nghiên cứu Rau quả\";s:9:\"issued_at\";s:10:\"2026-11-24\";s:10:\"expires_at\";s:10:\"2027-11-24\";s:8:\"batch_id\";i:8;}}s:23:\"certification_standards\";a:1:{i:0;s:7:\"VietGAP\";}s:10:\"created_at\";s:27:\"2026-11-17T13:54:30.000000Z\";}i:12;a:26:{s:2:\"id\";i:4;s:4:\"name\";s:28:\"Dưa lưới Taki nhà màng\";s:11:\"description\";s:83:\"Dưa lưới ruột cam giòn ngọt, trồng giá thể hữu cơ tại nhà màng\";s:4:\"unit\";s:12:\"quả ~1.5kg\";s:5:\"price\";d:120000;s:15:\"effective_price\";d:120000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/2d53e599-ed70-4d46-b058-ec63349d9627.jpg\";s:6:\"images\";a:1:{i:0;s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/2d53e599-ed70-4d46-b058-ec63349d9627.jpg\";}s:17:\"reward_point_rate\";d:3;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:0;s:8:\"batch_id\";N;s:8:\"category\";a:3:{s:2:\"id\";i:3;s:4:\"name\";s:21:\"Trái cây nhà màng\";s:11:\"description\";s:73:\"Trái cây canh tác công nghệ cao, thu hoạch chín cây tự nhiên\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:0;s:8:\"in_stock\";b:0;s:20:\"active_batches_count\";i:0;s:19:\"nearest_expiry_date\";N;s:19:\"latest_harvest_date\";N;s:13:\"trace_qr_code\";N;s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-17T13:54:30.000000Z\";}i:13;a:26:{s:2:\"id\";i:3;s:4:\"name\";s:19:\"Cải bó xôi Baby\";s:11:\"description\";s:49:\"Cải bó xôi non mềm, giàu sắt và vitamin\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:40000;s:15:\"effective_price\";d:28000;s:13:\"is_flash_sale\";b:1;s:16:\"discount_percent\";i:30;s:10:\"flash_sale\";a:9:{s:20:\"flash_sale_detail_id\";i:2;s:13:\"flash_sale_id\";i:2;s:12:\"program_name\";s:53:\"Xả kho cận hạn - Cải bó xôi Baby (#LH-0004)\";s:8:\"batch_id\";i:4;s:10:\"sale_price\";d:28000;s:11:\"quota_limit\";d:77;s:13:\"sold_quantity\";d:1;s:15:\"remaining_quota\";d:76;s:7:\"ends_at\";s:19:\"2026-11-28 11:21:00\";}s:9:\"image_url\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/1808fd12-b9f9-4f61-af34-78a54dad6f5c.jpg\";s:6:\"images\";a:1:{i:0;s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/1808fd12-b9f9-4f61-af34-78a54dad6f5c.jpg\";}s:17:\"reward_point_rate\";d:2;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:2;s:8:\"batch_id\";i:4;s:8:\"category\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:21:\"Rau ăn lá hữu cơ\";s:11:\"description\";s:70:\"Các loại rau xanh thu hoạch trong ngày, tươi giòn tự nhiên\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:76;s:8:\"in_stock\";b:1;s:20:\"active_batches_count\";i:1;s:19:\"nearest_expiry_date\";s:10:\"2026-11-30\";s:19:\"latest_harvest_date\";s:10:\"2026-11-12\";s:13:\"trace_qr_code\";s:17:\"QR-LH20261112-A03\";s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-17T13:54:30.000000Z\";}i:14;a:26:{s:2:\"id\";i:2;s:4:\"name\";s:23:\"Cà chua Beef hữu cơ\";s:11:\"description\";s:57:\"Cà chua quả to, thịt dày, ít hạt, giàu Lycopene\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:45000;s:15:\"effective_price\";d:45000;s:13:\"is_flash_sale\";b:0;s:16:\"discount_percent\";i:0;s:10:\"flash_sale\";N;s:9:\"image_url\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/cdbf3d1d-6943-4d85-8e8f-f04e99afdcdb.jpg\";s:6:\"images\";a:1:{i:0;s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/cdbf3d1d-6943-4d85-8e8f-f04e99afdcdb.jpg\";}s:17:\"reward_point_rate\";d:1.5;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:7;s:8:\"batch_id\";i:3;s:8:\"category\";a:3:{s:2:\"id\";i:2;s:4:\"name\";s:17:\"Củ quả sạch\";s:11:\"description\";s:74:\"Củ quả giàu dinh dưỡng trồng theo quy trình VietGAP / Hữu cơ\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:113;s:8:\"in_stock\";b:1;s:20:\"active_batches_count\";i:1;s:19:\"nearest_expiry_date\";s:10:\"2026-11-30\";s:19:\"latest_harvest_date\";s:10:\"2026-11-11\";s:13:\"trace_qr_code\";s:17:\"QR-LH20261111-A02\";s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-17T13:54:30.000000Z\";}i:15;a:26:{s:2:\"id\";i:1;s:4:\"name\";s:27:\"Xà lách Romaine hữu cơ\";s:11:\"description\";s:72:\"Xà lách lá giòn ngọt, trồng nhà màng không thuốc trừ sâu\";s:4:\"unit\";s:2:\"kg\";s:5:\"price\";d:35000;s:15:\"effective_price\";d:25000;s:13:\"is_flash_sale\";b:1;s:16:\"discount_percent\";i:29;s:10:\"flash_sale\";a:9:{s:20:\"flash_sale_detail_id\";i:1;s:13:\"flash_sale_id\";i:1;s:12:\"program_name\";s:67:\"Flash Sale Rau Tươi Trong Ngày - Giải Cứu Nông Sản Sạch\";s:8:\"batch_id\";i:1;s:10:\"sale_price\";d:25000;s:11:\"quota_limit\";d:30;s:13:\"sold_quantity\";d:3;s:15:\"remaining_quota\";d:27;s:7:\"ends_at\";s:19:\"2026-11-30 23:59:59\";}s:9:\"image_url\";s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/4810c51d-5528-4954-b92f-907ecbeebdfe.jpg\";s:6:\"images\";a:1:{i:0;s:109:\"https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/4810c51d-5528-4954-b92f-907ecbeebdfe.jpg\";}s:17:\"reward_point_rate\";d:2;s:6:\"status\";s:8:\"Dang_ban\";s:10:\"sold_count\";d:5.01;s:8:\"batch_id\";i:1;s:8:\"category\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:21:\"Rau ăn lá hữu cơ\";s:11:\"description\";s:70:\"Các loại rau xanh thu hoạch trong ngày, tươi giòn tự nhiên\";}s:4:\"farm\";a:3:{s:2:\"id\";i:1;s:4:\"name\";s:45:\"Nông Trại Xanh Thành Phố Hồ Chí Minh\";s:7:\"address\";s:46:\"Trường cao Đẳng Kỹ Thuật cao Thắng\";}s:15:\"available_stock\";d:190;s:8:\"in_stock\";b:1;s:20:\"active_batches_count\";i:4;s:19:\"nearest_expiry_date\";s:10:\"2026-11-30\";s:19:\"latest_harvest_date\";s:10:\"2026-11-26\";s:13:\"trace_qr_code\";s:17:\"QR-LH20261110-A01\";s:14:\"certifications\";a:0:{}s:23:\"certification_standards\";a:0:{}s:10:\"created_at\";s:27:\"2026-11-17T13:54:30.000000Z\";}}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795834279),
('laravel-cache-public_categories_list', 'O:29:\"Illuminate\\Support\\Collection\":2:{s:8:\"\0*\0items\";a:4:{i:0;a:8:{s:2:\"id\";i:1;s:4:\"name\";s:21:\"Rau ăn lá hữu cơ\";s:11:\"description\";s:70:\"Các loại rau xanh thu hoạch trong ngày, tươi giòn tự nhiên\";s:13:\"product_count\";i:5;s:14:\"products_count\";i:5;s:22:\"in_stock_product_count\";i:3;s:9:\"min_price\";d:22000;s:9:\"max_price\";d:65000;}i:1;a:8:{s:2:\"id\";i:2;s:4:\"name\";s:17:\"Củ quả sạch\";s:11:\"description\";s:74:\"Củ quả giàu dinh dưỡng trồng theo quy trình VietGAP / Hữu cơ\";s:13:\"product_count\";i:5;s:14:\"products_count\";i:5;s:22:\"in_stock_product_count\";i:4;s:9:\"min_price\";d:38000;s:9:\"max_price\";d:52000;}i:2;a:8:{s:2:\"id\";i:3;s:4:\"name\";s:21:\"Trái cây nhà màng\";s:11:\"description\";s:73:\"Trái cây canh tác công nghệ cao, thu hoạch chín cây tự nhiên\";s:13:\"product_count\";i:3;s:14:\"products_count\";i:3;s:22:\"in_stock_product_count\";i:0;s:9:\"min_price\";d:58000;s:9:\"max_price\";d:145000;}i:3;a:8:{s:2:\"id\";i:4;s:4:\"name\";s:27:\"Rau gia vị & Thảo mộc\";s:11:\"description\";s:72:\"Rau thơm, thảo mộc hữu cơ không thuốc bảo vệ thực vật\";s:13:\"product_count\";i:3;s:14:\"products_count\";i:3;s:22:\"in_stock_product_count\";i:0;s:9:\"min_price\";d:15000;s:9:\"max_price\";d:18000;}}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1795834157),
('laravel-cache-public_products__best_selling_4_p1', 'O:42:\"Illuminate\\Pagination\\LengthAwarePaginator\":12:{s:8:\"\0*\0items\";O:29:\"Illuminate\\Support\\Collection\":2:{s:8:\"\0*\0items\";a:4:{i:0;O:8:\"stdClass\":14:{s:2:\"id\";i:2;s:11:\"category_id\";i:2;s:13:\"category_name\";s:17:\"Củ quả sạch\";s:4:\"name\";s:23:\"Cà chua Beef hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:10:\"base_price\";s:8:\"45000.00\";s:13:\"current_price\";s:8:\"45000.00\";s:15:\"available_stock\";s:6:\"113.00\";s:5:\"image\";s:89:\"https://images.unsplash.com/photo-1546094096-0df4bcaaa337?auto=format&fit=crop&w=600&q=80\";s:6:\"origin\";s:26:\"Nông Trại Xanh Củ Chi\";s:10:\"sold_count\";s:4:\"7.00\";s:8:\"batch_id\";s:1:\"3\";s:7:\"qr_code\";s:17:\"QR-LH20261111-A02\";s:13:\"certification\";s:7:\"VietGAP\";}i:1;O:8:\"stdClass\":14:{s:2:\"id\";i:5;s:11:\"category_id\";i:2;s:13:\"category_name\";s:17:\"Củ quả sạch\";s:4:\"name\";s:24:\"Cà rốt Baby hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:10:\"base_price\";s:8:\"38000.00\";s:13:\"current_price\";s:8:\"38000.00\";s:15:\"available_stock\";s:6:\"197.00\";s:5:\"image\";s:92:\"https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?auto=format&fit=crop&w=600&q=80\";s:6:\"origin\";s:26:\"Nông Trại Xanh Củ Chi\";s:10:\"sold_count\";s:4:\"3.00\";s:8:\"batch_id\";s:1:\"5\";s:7:\"qr_code\";s:17:\"QR-LH20261112-A04\";s:13:\"certification\";s:7:\"VietGAP\";}i:2;O:8:\"stdClass\":14:{s:2:\"id\";i:1;s:11:\"category_id\";i:1;s:13:\"category_name\";s:21:\"Rau ăn lá hữu cơ\";s:4:\"name\";s:27:\"Xà lách Romaine hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:10:\"base_price\";s:8:\"35000.00\";s:13:\"current_price\";s:8:\"35000.00\";s:15:\"available_stock\";s:6:\"150.00\";s:5:\"image\";s:92:\"https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?auto=format&fit=crop&w=600&q=80\";s:6:\"origin\";s:26:\"Nông Trại Xanh Củ Chi\";s:10:\"sold_count\";s:4:\"2.00\";s:8:\"batch_id\";s:1:\"2\";s:7:\"qr_code\";s:18:\"QR-LH20261113-A01B\";s:13:\"certification\";s:14:\"Hữu cơ TCVN\";}i:3;O:8:\"stdClass\":14:{s:2:\"id\";i:3;s:11:\"category_id\";i:1;s:13:\"category_name\";s:21:\"Rau ăn lá hữu cơ\";s:4:\"name\";s:19:\"Cải bó xôi Baby\";s:4:\"unit\";s:2:\"kg\";s:10:\"base_price\";s:8:\"40000.00\";s:13:\"current_price\";s:8:\"40000.00\";s:15:\"available_stock\";s:5:\"77.00\";s:5:\"image\";s:92:\"https://images.unsplash.com/photo-1576045057995-568f588f82fb?auto=format&fit=crop&w=600&q=80\";s:6:\"origin\";s:26:\"Nông Trại Xanh Củ Chi\";s:10:\"sold_count\";s:4:\"1.00\";s:8:\"batch_id\";s:1:\"4\";s:7:\"qr_code\";s:17:\"QR-LH20261112-A03\";s:13:\"certification\";s:14:\"Hữu cơ TCVN\";}}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}s:10:\"\0*\0perPage\";i:4;s:14:\"\0*\0currentPage\";i:1;s:7:\"\0*\0path\";s:34:\"http://127.0.0.1:8000/api/products\";s:8:\"\0*\0query\";a:0:{}s:11:\"\0*\0fragment\";N;s:11:\"\0*\0pageName\";s:4:\"page\";s:28:\"\0*\0escapeWhenCastingToString\";b:0;s:10:\"onEachSide\";i:3;s:10:\"\0*\0options\";a:2:{s:4:\"path\";s:34:\"http://127.0.0.1:8000/api/products\";s:8:\"pageName\";s:4:\"page\";}s:8:\"\0*\0total\";i:6;s:11:\"\0*\0lastPage\";i:2;}', 1794925822),
('laravel-cache-public_products_v2__best_selling_4_p1', 'O:42:\"Illuminate\\Pagination\\LengthAwarePaginator\":12:{s:8:\"\0*\0items\";O:29:\"Illuminate\\Support\\Collection\":2:{s:8:\"\0*\0items\";a:4:{i:0;O:8:\"stdClass\":14:{s:2:\"id\";i:2;s:11:\"category_id\";i:2;s:13:\"category_name\";s:17:\"Củ quả sạch\";s:4:\"name\";s:23:\"Cà chua Beef hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:10:\"base_price\";s:8:\"45000.00\";s:13:\"current_price\";s:8:\"45000.00\";s:15:\"available_stock\";s:6:\"113.00\";s:5:\"image\";s:89:\"https://images.unsplash.com/photo-1546094096-0df4bcaaa337?auto=format&fit=crop&w=600&q=80\";s:6:\"origin\";s:26:\"Nông Trại Xanh Củ Chi\";s:10:\"sold_count\";s:4:\"7.00\";s:8:\"batch_id\";s:1:\"3\";s:7:\"qr_code\";s:17:\"QR-LH20261111-A02\";s:13:\"certification\";s:7:\"VietGAP\";}i:1;O:8:\"stdClass\":14:{s:2:\"id\";i:5;s:11:\"category_id\";i:2;s:13:\"category_name\";s:17:\"Củ quả sạch\";s:4:\"name\";s:24:\"Cà rốt Baby hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:10:\"base_price\";s:8:\"38000.00\";s:13:\"current_price\";s:8:\"38000.00\";s:15:\"available_stock\";s:6:\"197.00\";s:5:\"image\";s:92:\"https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?auto=format&fit=crop&w=600&q=80\";s:6:\"origin\";s:26:\"Nông Trại Xanh Củ Chi\";s:10:\"sold_count\";s:4:\"3.00\";s:8:\"batch_id\";s:1:\"5\";s:7:\"qr_code\";s:17:\"QR-LH20261112-A04\";s:13:\"certification\";s:7:\"VietGAP\";}i:2;O:8:\"stdClass\":14:{s:2:\"id\";i:1;s:11:\"category_id\";i:1;s:13:\"category_name\";s:21:\"Rau ăn lá hữu cơ\";s:4:\"name\";s:27:\"Xà lách Romaine hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:10:\"base_price\";s:8:\"35000.00\";s:13:\"current_price\";s:8:\"25000.00\";s:15:\"available_stock\";s:6:\"150.00\";s:5:\"image\";s:92:\"https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?auto=format&fit=crop&w=600&q=80\";s:6:\"origin\";s:26:\"Nông Trại Xanh Củ Chi\";s:10:\"sold_count\";s:4:\"2.00\";s:8:\"batch_id\";s:1:\"2\";s:7:\"qr_code\";s:18:\"QR-LH20261113-A01B\";s:13:\"certification\";s:14:\"Hữu cơ TCVN\";}i:3;O:8:\"stdClass\":14:{s:2:\"id\";i:3;s:11:\"category_id\";i:1;s:13:\"category_name\";s:21:\"Rau ăn lá hữu cơ\";s:4:\"name\";s:19:\"Cải bó xôi Baby\";s:4:\"unit\";s:2:\"kg\";s:10:\"base_price\";s:8:\"40000.00\";s:13:\"current_price\";s:8:\"40000.00\";s:15:\"available_stock\";s:4:\"0.00\";s:5:\"image\";s:92:\"https://images.unsplash.com/photo-1576045057995-568f588f82fb?auto=format&fit=crop&w=600&q=80\";s:6:\"origin\";s:26:\"Nông Trại Xanh Củ Chi\";s:10:\"sold_count\";s:4:\"1.00\";s:8:\"batch_id\";N;s:7:\"qr_code\";N;s:13:\"certification\";s:14:\"Hữu cơ TCVN\";}}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}s:10:\"\0*\0perPage\";i:4;s:14:\"\0*\0currentPage\";i:1;s:7:\"\0*\0path\";s:34:\"http://127.0.0.1:8000/api/products\";s:8:\"\0*\0query\";a:0:{}s:11:\"\0*\0fragment\";N;s:11:\"\0*\0pageName\";s:4:\"page\";s:28:\"\0*\0escapeWhenCastingToString\";b:0;s:10:\"onEachSide\";i:3;s:10:\"\0*\0options\";a:2:{s:4:\"path\";s:34:\"http://127.0.0.1:8000/api/products\";s:8:\"pageName\";s:4:\"page\";}s:8:\"\0*\0total\";i:6;s:11:\"\0*\0lastPage\";i:2;}', 1794990862);
INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('laravel-cache-public_subscription_packages_v2', 'a:2:{i:0;O:8:\"stdClass\":11:{s:2:\"id\";i:1;s:4:\"name\";s:50:\"Gói Rau Củ Gia Đình 3kg (Giao 2 lần/tuần)\";s:11:\"description\";s:124:\"Cung cấp 3kg rau củ hữu cơ tươi mới mỗi lần giao vào Thứ Ba và Thứ Sáu hằng tuần (8 lần/tháng).\";s:5:\"price\";d:5810;s:15:\"duration_months\";i:1;s:19:\"weight_per_delivery\";d:3;s:14:\"original_price\";d:664000;s:16:\"discount_percent\";i:99;s:21:\"single_delivery_price\";d:83000;s:20:\"estimated_deliveries\";i:8;s:5:\"items\";a:2:{i:0;O:8:\"stdClass\":6:{s:10:\"package_id\";i:1;s:10:\"product_id\";i:2;s:12:\"product_name\";s:23:\"Cà chua Beef hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:10:\"unit_price\";d:45000;s:8:\"quantity\";d:1;}i:1;O:8:\"stdClass\":6:{s:10:\"package_id\";i:1;s:10:\"product_id\";i:5;s:12:\"product_name\";s:24:\"Cà rốt Baby hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:10:\"unit_price\";d:38000;s:8:\"quantity\";d:1;}}}i:1;O:8:\"stdClass\":11:{s:2:\"id\";i:3;s:4:\"name\";s:34:\"Gói Gia Đình ( Dinh Dưỡng 2)\";s:11:\"description\";s:65:\"Gói rau dinh dưỡng từ nhà màng, công nghệ Nhật Bản\";s:5:\"price\";d:448000;s:15:\"duration_months\";i:1;s:19:\"weight_per_delivery\";d:4;s:14:\"original_price\";d:560000;s:16:\"discount_percent\";i:20;s:21:\"single_delivery_price\";d:140000;s:20:\"estimated_deliveries\";i:4;s:5:\"items\";a:4:{i:0;O:8:\"stdClass\":6:{s:10:\"package_id\";i:3;s:10:\"product_id\";i:15;s:12:\"product_name\";s:19:\"Hành lá hữu cơ\";s:4:\"unit\";s:8:\"bó 200g\";s:10:\"unit_price\";d:16000;s:8:\"quantity\";d:1;}i:1;O:8:\"stdClass\":6:{s:10:\"package_id\";i:3;s:10:\"product_id\";i:14;s:12:\"product_name\";s:28:\"Cà chua bi mật nhà màng\";s:4:\"unit\";s:10:\"hộp 500g\";s:10:\"unit_price\";d:58000;s:8:\"quantity\";d:1;}i:2;O:8:\"stdClass\":6:{s:10:\"package_id\";i:3;s:10:\"product_id\";i:9;s:12:\"product_name\";s:22:\"Cải ngọt hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:10:\"unit_price\";d:28000;s:8:\"quantity\";d:1;}i:3;O:8:\"stdClass\":6:{s:10:\"package_id\";i:3;s:10:\"product_id\";i:5;s:12:\"product_name\";s:24:\"Cà rốt Baby hữu cơ\";s:4:\"unit\";s:2:\"kg\";s:10:\"unit_price\";d:38000;s:8:\"quantity\";d:1;}}}}', 1795833270),
('laravel-cache-system_settings_config', 'a:9:{s:24:\"delivery_max_distance_km\";i:25;s:17:\"shipping_fee_base\";i:20000;s:19:\"shipping_fee_per_km\";i:5000;s:17:\"fefo_warning_days\";i:3;s:23:\"flash_sale_discount_pct\";i:40;s:17:\"reward_point_rate\";i:1000;s:24:\"auto_cancel_unpaid_hours\";i:24;s:15:\"support_hotline\";s:9:\"1900 8888\";s:13:\"support_email\";s:19:\"cskh@nongsansach.vn\";}', 1795009175),
('xanhfarm-nong-san-sach-cache-public_categories_list', 'O:29:\"Illuminate\\Support\\Collection\":2:{s:8:\"\0*\0items\";a:4:{i:0;a:8:{s:2:\"id\";i:1;s:4:\"name\";s:21:\"Rau ăn lá hữu cơ\";s:11:\"description\";s:70:\"Các loại rau xanh thu hoạch trong ngày, tươi giòn tự nhiên\";s:13:\"product_count\";i:5;s:14:\"products_count\";i:5;s:22:\"in_stock_product_count\";i:3;s:9:\"min_price\";d:22000;s:9:\"max_price\";d:65000;}i:1;a:8:{s:2:\"id\";i:2;s:4:\"name\";s:17:\"Củ quả sạch\";s:11:\"description\";s:74:\"Củ quả giàu dinh dưỡng trồng theo quy trình VietGAP / Hữu cơ\";s:13:\"product_count\";i:5;s:14:\"products_count\";i:5;s:22:\"in_stock_product_count\";i:4;s:9:\"min_price\";d:38000;s:9:\"max_price\";d:52000;}i:2;a:8:{s:2:\"id\";i:3;s:4:\"name\";s:21:\"Trái cây nhà màng\";s:11:\"description\";s:73:\"Trái cây canh tác công nghệ cao, thu hoạch chín cây tự nhiên\";s:13:\"product_count\";i:3;s:14:\"products_count\";i:3;s:22:\"in_stock_product_count\";i:0;s:9:\"min_price\";d:58000;s:9:\"max_price\";d:145000;}i:3;a:8:{s:2:\"id\";i:4;s:4:\"name\";s:27:\"Rau gia vị & Thảo mộc\";s:11:\"description\";s:72:\"Rau thơm, thảo mộc hữu cơ không thuốc bảo vệ thực vật\";s:13:\"product_count\";i:3;s:14:\"products_count\";i:3;s:22:\"in_stock_product_count\";i:0;s:9:\"min_price\";d:15000;s:9:\"max_price\";d:18000;}}s:28:\"\0*\0escapeWhenCastingToString\";b:0;}', 1796048115);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `cau_hinh_he_thong`
--

CREATE TABLE `cau_hinh_he_thong` (
  `Khoa` varchar(100) NOT NULL,
  `Gia_tri` text DEFAULT NULL,
  `Mo_ta` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `cau_hinh_he_thong`
--

INSERT INTO `cau_hinh_he_thong` (`Khoa`, `Gia_tri`, `Mo_ta`, `created_at`, `updated_at`) VALUES
('diem_quy_doi_vnd', '500', 'Số tiền giảm tương ứng với một điểm thưởng Loyalty (VNĐ/điểm)', '2026-11-21 15:44:07', '2026-11-22 06:07:21'),
('don_gia_ship_km', '2000', 'Đơn giá phí giao hàng tính trên mỗi kilômét (VNĐ/km)', '2026-11-22 05:58:39', '2026-11-30 14:11:08'),
('phi_giao_hang_moi_km', '2000', 'Đơn giá phí giao hàng tính trên mỗi kilômét (VND/km)', '2026-11-22 05:49:58', '2026-11-22 05:49:58');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `chi_tiet_don_hang`
--

CREATE TABLE `chi_tiet_don_hang` (
  `Ma_ct_don_hang` bigint(20) UNSIGNED NOT NULL,
  `Ma_don_hang` bigint(20) UNSIGNED NOT NULL,
  `Ma_san_pham` bigint(20) UNSIGNED NOT NULL,
  `Ma_ct_flash_sale` bigint(20) UNSIGNED DEFAULT NULL,
  `So_luong` decimal(10,2) NOT NULL,
  `Don_gia` decimal(12,2) NOT NULL,
  `Thanh_tien` decimal(12,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `chi_tiet_don_hang`
--

INSERT INTO `chi_tiet_don_hang` (`Ma_ct_don_hang`, `Ma_don_hang`, `Ma_san_pham`, `Ma_ct_flash_sale`, `So_luong`, `Don_gia`, `Thanh_tien`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, 2.00, 25000.00, 50000.00, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 1, 2, NULL, 3.00, 45000.00, 135000.00, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 2, 2, NULL, 2.00, 45000.00, 90000.00, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 2, 5, NULL, 2.00, 38000.00, 76000.00, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(5, 3, 2, NULL, 1.00, 0.00, 0.00, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(6, 3, 3, NULL, 1.00, 0.00, 0.00, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(7, 3, 5, NULL, 1.00, 0.00, 0.00, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(8, 4, 2, NULL, 1.00, 0.00, 0.00, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(9, 5, 1, NULL, 1.01, 35000.00, 35350.00, '2026-11-20 13:51:36', '2026-11-20 13:51:36'),
(10, 5, 15, NULL, 1.01, 16000.00, 16160.00, '2026-11-20 13:51:36', '2026-11-20 13:51:36'),
(11, 5, 14, NULL, 1.00, 58000.00, 58000.00, '2026-11-20 13:51:36', '2026-11-20 13:51:36'),
(12, 6, 14, NULL, 1.00, 58000.00, 58000.00, '2026-11-20 14:45:04', '2026-11-20 14:45:04'),
(13, 7, 14, NULL, 1.00, 58000.00, 58000.00, '2026-11-20 14:53:18', '2026-11-20 14:53:18'),
(14, 8, 14, NULL, 1.00, 58000.00, 58000.00, '2026-11-21 00:38:02', '2026-11-21 00:38:02'),
(15, 9, 14, NULL, 1.00, 58000.00, 58000.00, '2026-11-21 03:25:09', '2026-11-21 03:25:09'),
(16, 10, 14, NULL, 1.00, 58000.00, 58000.00, '2026-11-21 03:51:53', '2026-11-21 03:51:53'),
(17, 11, 14, NULL, 1.00, 58000.00, 58000.00, '2026-11-21 09:34:41', '2026-11-21 09:34:41'),
(18, 12, 14, NULL, 1.00, 58000.00, 58000.00, '2026-11-21 09:36:28', '2026-11-21 09:36:28'),
(19, 13, 14, NULL, 2.00, 58000.00, 116000.00, '2026-11-21 14:54:43', '2026-11-21 14:54:43'),
(20, 14, 14, NULL, 2.00, 58000.00, 116000.00, '2026-11-22 06:10:16', '2026-11-22 06:10:16'),
(21, 15, 5, NULL, 1.00, 38000.00, 38000.00, '2026-11-25 01:34:32', '2026-11-25 01:34:32'),
(22, 16, 5, NULL, 1.00, 38000.00, 38000.00, '2026-11-25 01:35:00', '2026-11-25 01:35:00'),
(23, 17, 5, NULL, 1.00, 38000.00, 38000.00, '2026-11-25 01:37:51', '2026-11-25 01:37:51'),
(24, 18, 5, NULL, 1.00, 38000.00, 38000.00, '2026-11-25 01:41:46', '2026-11-25 01:41:46'),
(25, 19, 14, NULL, 1.00, 58000.00, 58000.00, '2026-11-25 01:54:40', '2026-11-25 01:54:40'),
(26, 20, 1, NULL, 1.00, 0.00, 0.00, '2026-11-25 02:43:34', '2026-11-25 02:43:34'),
(27, 21, 1, NULL, 1.00, 0.00, 0.00, '2026-11-25 02:46:38', '2026-11-25 02:46:38'),
(28, 22, 1, NULL, 1.00, 0.00, 0.00, '2026-11-25 02:50:50', '2026-11-25 02:50:50'),
(29, 23, 5, NULL, 1.00, 38000.00, 38000.00, '2026-11-25 03:04:17', '2026-11-25 03:04:17'),
(30, 24, 12, NULL, 1.00, 48000.00, 48000.00, '2026-11-27 06:58:34', '2026-11-27 06:58:34'),
(33, 27, 3, 2, 1.00, 28000.00, 28000.00, '2026-11-28 02:04:47', '2026-11-28 02:04:47'),
(34, 28, 1, 1, 1.00, 25000.00, 25000.00, '2026-11-28 02:06:06', '2026-11-28 02:06:06'),
(35, 29, 1, 1, 1.00, 25000.00, 25000.00, '2026-11-28 02:07:15', '2026-11-28 02:07:15'),
(36, 30, 1, NULL, 1.00, 0.00, 0.00, '2026-11-28 02:10:23', '2026-11-28 02:10:23'),
(37, 31, 3, 2, 1.00, 28000.00, 28000.00, '2026-11-28 02:31:15', '2026-11-28 02:31:15');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `chi_tiet_flash_sale`
--

CREATE TABLE `chi_tiet_flash_sale` (
  `Ma_ct_flash_sale` bigint(20) UNSIGNED NOT NULL,
  `Ma_flash_sale` bigint(20) UNSIGNED NOT NULL,
  `Ma_lo_hang` bigint(20) UNSIGNED NOT NULL,
  `Gia_giam` decimal(12,2) NOT NULL,
  `So_luong_gioi_han` decimal(10,2) NOT NULL,
  `So_luong_da_ban` decimal(10,2) NOT NULL DEFAULT 0.00,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `chi_tiet_flash_sale`
--

INSERT INTO `chi_tiet_flash_sale` (`Ma_ct_flash_sale`, `Ma_flash_sale`, `Ma_lo_hang`, `Gia_giam`, `So_luong_gioi_han`, `So_luong_da_ban`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 25000.00, 30.00, 3.00, '2026-11-17 13:54:30', '2026-11-28 02:07:15'),
(2, 2, 4, 28000.00, 77.00, 1.00, '2026-11-28 01:21:23', '2026-11-28 02:31:15');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `chi_tiet_gio_hang`
--

CREATE TABLE `chi_tiet_gio_hang` (
  `Ma_ct_gio_hang` bigint(20) UNSIGNED NOT NULL,
  `Ma_gio_hang` bigint(20) UNSIGNED NOT NULL,
  `Ma_san_pham` bigint(20) UNSIGNED NOT NULL,
  `So_luong` decimal(10,2) NOT NULL DEFAULT 1.00,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `chi_tiet_gio_hang`
--

INSERT INTO `chi_tiet_gio_hang` (`Ma_ct_gio_hang`, `Ma_gio_hang`, `Ma_san_pham`, `So_luong`, `created_at`, `updated_at`) VALUES
(16, 3, 14, 2.00, '2026-11-23 07:46:05', '2026-11-23 13:34:32'),
(17, 3, 5, 1.00, '2026-11-23 13:34:35', '2026-11-23 13:34:35'),
(34, 4, 1, 3.00, '2026-11-28 02:44:26', '2026-11-28 02:47:02');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `chi_tiet_goi`
--

CREATE TABLE `chi_tiet_goi` (
  `Ma_ct_goi` bigint(20) UNSIGNED NOT NULL,
  `Ma_goi` bigint(20) UNSIGNED NOT NULL,
  `Ma_san_pham` bigint(20) UNSIGNED NOT NULL,
  `So_luong` decimal(10,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `chi_tiet_goi`
--

INSERT INTO `chi_tiet_goi` (`Ma_ct_goi`, `Ma_goi`, `Ma_san_pham`, `So_luong`, `created_at`, `updated_at`) VALUES
(9, 3, 15, 1.00, '2026-11-22 06:52:11', '2026-11-22 06:52:11'),
(10, 3, 14, 1.00, '2026-11-22 06:52:11', '2026-11-22 06:52:11'),
(11, 3, 9, 1.00, '2026-11-22 06:52:11', '2026-11-22 06:52:11'),
(12, 3, 5, 1.00, '2026-11-22 06:52:11', '2026-11-22 06:52:11'),
(16, 1, 2, 1.00, '2026-11-28 00:54:23', '2026-11-28 00:54:23'),
(17, 1, 5, 1.00, '2026-11-28 00:54:23', '2026-11-28 00:54:23');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `chung_nhan`
--

CREATE TABLE `chung_nhan` (
  `Ma_chung_nhan` bigint(20) UNSIGNED NOT NULL,
  `Ma_lo_hang` bigint(20) UNSIGNED DEFAULT NULL,
  `Ma_san_pham` bigint(20) UNSIGNED DEFAULT NULL,
  `Ten_chung_nhan` varchar(150) NOT NULL,
  `To_chuc_cap` varchar(150) NOT NULL,
  `Ngay_cap` date NOT NULL,
  `Ngay_het_han` date DEFAULT NULL,
  `Duong_dan_tep` varchar(500) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `chung_nhan`
--

INSERT INTO `chung_nhan` (`Ma_chung_nhan`, `Ma_lo_hang`, `Ma_san_pham`, `Ten_chung_nhan`, `To_chuc_cap`, `Ngay_cap`, `Ngay_het_han`, `Duong_dan_tep`, `created_at`, `updated_at`) VALUES
(12, 8, 5, 'Chứng nhận VietGAP Trồng trọt', 'Viện Nghiên cứu Rau quả', '2026-11-24', '2027-11-24', 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/certificates/2026/11/4045e305-2415-4314-84c9-760d6a147f72.webp', '2026-11-24 07:15:05', '2026-11-24 07:15:05');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `chuong_trinh_flash_sale`
--

CREATE TABLE `chuong_trinh_flash_sale` (
  `Ma_flash_sale` bigint(20) UNSIGNED NOT NULL,
  `Ma_sales_tao` bigint(20) UNSIGNED DEFAULT NULL,
  `Ten_chuong_trinh` varchar(150) NOT NULL,
  `Thoi_gian_bat_dau` datetime NOT NULL,
  `Thoi_gian_ket_thuc` datetime NOT NULL,
  `Trang_thai` enum('Sap_dien_ra','Dang_dien_ra','Da_ket_thuc') NOT NULL DEFAULT 'Sap_dien_ra',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `chuong_trinh_flash_sale`
--

INSERT INTO `chuong_trinh_flash_sale` (`Ma_flash_sale`, `Ma_sales_tao`, `Ten_chuong_trinh`, `Thoi_gian_bat_dau`, `Thoi_gian_ket_thuc`, `Trang_thai`, `created_at`, `updated_at`) VALUES
(1, 2, 'Flash Sale Rau Tươi Trong Ngày - Giải Cứu Nông Sản Sạch', '2026-11-12 00:00:00', '2026-11-30 23:59:59', 'Dang_dien_ra', '2026-11-17 13:54:30', '2026-11-17 14:40:42'),
(2, 2, 'Xả kho cận hạn - Cải bó xôi Baby (#LH-0004)', '2026-11-28 08:21:00', '2026-11-28 11:21:00', 'Dang_dien_ra', '2026-11-28 01:21:23', '2026-11-28 01:21:23');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `dang_ky_goi`
--

CREATE TABLE `dang_ky_goi` (
  `Ma_dang_ky` bigint(20) UNSIGNED NOT NULL,
  `Ma_nguoi_dung` bigint(20) UNSIGNED NOT NULL,
  `Ma_goi` bigint(20) UNSIGNED NOT NULL,
  `Ma_dia_chi` bigint(20) UNSIGNED NOT NULL,
  `Ngay_bat_dau` date NOT NULL,
  `Ngay_ket_thuc` date NOT NULL,
  `Trang_thai` enum('Cho_thanh_toan','Dang_hoat_dong','Tam_dung','Het_han','Da_huy') NOT NULL DEFAULT 'Cho_thanh_toan',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `Yeu_cau_idempotency` char(36) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `dang_ky_goi`
--

INSERT INTO `dang_ky_goi` (`Ma_dang_ky`, `Ma_nguoi_dung`, `Ma_goi`, `Ma_dia_chi`, `Ngay_bat_dau`, `Ngay_ket_thuc`, `Trang_thai`, `created_at`, `updated_at`, `Yeu_cau_idempotency`) VALUES
(1, 5, 1, 1, '2026-11-01', '2026-11-30', 'Dang_hoat_dong', '2026-11-17 13:54:30', '2026-11-17 13:54:30', NULL),
(2, 5, 1, 1, '2026-11-21', '2026-12-20', 'Da_huy', '2026-11-21 15:46:21', '2026-11-22 04:37:14', '78800289-bf6d-444d-91a5-956a6f5da954');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `danh_muc`
--

CREATE TABLE `danh_muc` (
  `Ma_danh_muc` bigint(20) UNSIGNED NOT NULL,
  `Ten_danh_muc` varchar(150) NOT NULL,
  `Mo_ta` text DEFAULT NULL,
  `Trang_thai` enum('Hoat_dong','Tam_an') NOT NULL DEFAULT 'Hoat_dong',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `danh_muc`
--

INSERT INTO `danh_muc` (`Ma_danh_muc`, `Ten_danh_muc`, `Mo_ta`, `Trang_thai`, `created_at`, `updated_at`) VALUES
(1, 'Rau ăn lá hữu cơ', 'Các loại rau xanh thu hoạch trong ngày, tươi giòn tự nhiên', 'Hoat_dong', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 'Củ quả sạch', 'Củ quả giàu dinh dưỡng trồng theo quy trình VietGAP / Hữu cơ', 'Hoat_dong', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 'Trái cây nhà màng', 'Trái cây canh tác công nghệ cao, thu hoạch chín cây tự nhiên', 'Hoat_dong', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 'Rau gia vị & Thảo mộc', 'Rau thơm, thảo mộc hữu cơ không thuốc bảo vệ thực vật', 'Hoat_dong', '2026-11-17 13:54:30', '2026-11-17 13:54:30');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `dia_chi_giao_hang`
--

CREATE TABLE `dia_chi_giao_hang` (
  `Ma_dia_chi` bigint(20) UNSIGNED NOT NULL,
  `Ma_nguoi_dung` bigint(20) UNSIGNED NOT NULL,
  `Ten_nguoi_nhan` varchar(150) NOT NULL,
  `So_dien_thoai_nguoi_nhan` varchar(15) NOT NULL,
  `Dia_chi_chi_tiet` varchar(255) NOT NULL,
  `Phuong_xa` varchar(100) NOT NULL,
  `Quan_huyen` varchar(100) NOT NULL,
  `Tinh_thanh` varchar(100) NOT NULL,
  `Vi_do` decimal(10,7) NOT NULL,
  `Kinh_do` decimal(10,7) NOT NULL,
  `La_mac_dinh` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `dia_chi_giao_hang`
--

INSERT INTO `dia_chi_giao_hang` (`Ma_dia_chi`, `Ma_nguoi_dung`, `Ten_nguoi_nhan`, `So_dien_thoai_nguoi_nhan`, `Dia_chi_chi_tiet`, `Phuong_xa`, `Quan_huyen`, `Tinh_thanh`, `Vi_do`, `Kinh_do`, `La_mac_dinh`, `created_at`, `updated_at`) VALUES
(1, 5, 'Đặng Ngọc Anh', '0912345678', '120 Nguyễn Đình Chiểu', 'Phường Võ Thị Sáu', 'Quận 3', 'TP. Hồ Chí Minh', 10.7843824, 106.6955506, 1, '2026-11-17 13:54:30', '2026-11-21 14:56:24'),
(2, 5, 'Đặng Ngọc Anh (Cơ quan)', '0912345678', '45 Lê Duẩn', 'Phường Bến Nghé', 'Quận 1', 'TP. Hồ Chí Minh', 10.7812300, 106.7001500, 0, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 6, 'Võ Quốc Bảo', '0987654321', '314 ', 'Ấp Chánh ', 'Gò Dầu', 'Tây Ninh', 10.7981200, 106.6873100, 1, '2026-11-17 13:54:30', '2026-11-19 03:15:42'),
(4, 6, 'Võ Quốc Bảo', '0838426840', '206/18 Đường số 20', 'Phường 5', 'Quận Gò Vấp', 'TP HCM', 10.8365898, 106.6895207, 0, '2026-11-20 13:42:06', '2026-11-20 13:42:06'),
(5, 7, 'Nguyễn Hoài Linh', '0838426870', '208/16', 'An Nhơn', '', 'TP. Hồ Chí Minh', 10.8377278, 106.6815564, 1, '2026-11-21 03:50:56', '2026-11-21 03:50:56'),
(6, 7, 'Nguyễn Hoài Linh', '0838426870', '180 Điện Biên Phủ', 'Xuân Hòa', '', 'TP. Hồ Chí Minh', 10.7848176, 106.6920591, 0, '2026-11-21 09:36:18', '2026-11-21 09:36:18'),
(7, 5, 'Đặng Ngọc Anh', '0912345678', '206/18', 'An Nhơn', '', 'TP. Hồ Chí Minh', 10.8365825, 106.6894602, 0, '2026-11-22 05:44:28', '2026-11-22 05:44:28'),
(8, 6, 'Test', '0123456789', '65 Huỳnh Thúc Kháng', 'Sài Gòn', '', 'TP. Hồ Chí Minh', 10.7719055, 106.7012077, 0, '2026-11-25 02:24:53', '2026-11-25 02:24:53'),
(9, 8, 'Lê Minh Quân', '0123456789', '546 Dương Quảng Hàm', 'Gò Vấp', '', 'TP. Hồ Chí Minh', 10.8378938, 106.6827560, 1, '2026-11-28 02:03:52', '2026-11-28 02:03:52');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `diem_tich_luy`
--

CREATE TABLE `diem_tich_luy` (
  `Ma_gd_diem` bigint(20) UNSIGNED NOT NULL,
  `Ma_nguoi_dung` bigint(20) UNSIGNED NOT NULL,
  `Ma_don_hang` bigint(20) UNSIGNED DEFAULT NULL,
  `Loai_giao_dich` enum('Tich_diem','Su_dung','Hoan_diem') NOT NULL,
  `So_diem` int(11) NOT NULL,
  `Mo_ta` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `diem_tich_luy`
--

INSERT INTO `diem_tich_luy` (`Ma_gd_diem`, `Ma_nguoi_dung`, `Ma_don_hang`, `Loai_giao_dich`, `So_diem`, `Mo_ta`, `created_at`, `updated_at`) VALUES
(1, 5, NULL, 'Tich_diem', 100, 'Tặng 100 điểm chào mừng thành viên mới', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 5, 1, 'Su_dung', -50, 'Sử dụng 50 điểm giảm 50.000đ cho đơn hàng #1', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 5, 1, 'Tich_diem', 1000, 'Tích điểm hoàn thành đơn hàng #1', '2026-11-17 13:54:30', '2026-11-21 14:56:37'),
(4, 5, 2, 'Tich_diem', 19, 'Tích điểm hoàn thành đơn hàng #2', '2026-11-17 13:54:30', '2026-11-17 13:54:30');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `don_hang`
--

CREATE TABLE `don_hang` (
  `Ma_don_hang` bigint(20) UNSIGNED NOT NULL,
  `Ma_nguoi_dung` bigint(20) UNSIGNED NOT NULL,
  `Ma_dia_chi` bigint(20) UNSIGNED NOT NULL,
  `Ma_nhan_vien_xac_nhan` bigint(20) UNSIGNED DEFAULT NULL,
  `Ma_dang_ky_goi` bigint(20) UNSIGNED DEFAULT NULL,
  `Ma_don_goc` bigint(20) UNSIGNED DEFAULT NULL,
  `Ma_khieu_nai` bigint(20) UNSIGNED DEFAULT NULL,
  `Loai_don` enum('Mua_le','Dinh_ky','Giao_bu') NOT NULL DEFAULT 'Mua_le',
  `Ngay_dat` datetime NOT NULL DEFAULT current_timestamp(),
  `Tien_hang` decimal(12,2) NOT NULL DEFAULT 0.00,
  `Khoang_cach_km` decimal(8,2) NOT NULL DEFAULT 0.00,
  `Phi_giao_hang` decimal(12,2) NOT NULL DEFAULT 0.00,
  `So_diem_su_dung` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `Tien_giam_tu_diem` decimal(12,2) NOT NULL DEFAULT 0.00,
  `Tong_tien` decimal(12,2) NOT NULL DEFAULT 0.00,
  `Trang_thai` enum('Cho_thanh_toan','Cho_xac_nhan','Da_xac_nhan','Dang_giao','Hoan_thanh','Da_huy') NOT NULL DEFAULT 'Cho_thanh_toan',
  `Ghi_chu` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `don_hang`
--

INSERT INTO `don_hang` (`Ma_don_hang`, `Ma_nguoi_dung`, `Ma_dia_chi`, `Ma_nhan_vien_xac_nhan`, `Ma_dang_ky_goi`, `Ma_don_goc`, `Ma_khieu_nai`, `Loai_don`, `Ngay_dat`, `Tien_hang`, `Khoang_cach_km`, `Phi_giao_hang`, `So_diem_su_dung`, `Tien_giam_tu_diem`, `Tong_tien`, `Trang_thai`, `Ghi_chu`, `created_at`, `updated_at`) VALUES
(1, 5, 1, 2, NULL, NULL, NULL, 'Mua_le', '2026-11-12 09:15:00', 185000.00, 12.50, 25000.00, 50, 50000.00, 160000.00, 'Hoan_thanh', 'Giao giờ hành chính giúp mình', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 5, 1, 2, NULL, NULL, NULL, 'Mua_le', '2026-11-12 14:20:00', 166000.00, 12.50, 25000.00, 0, 0.00, 191000.00, 'Hoan_thanh', NULL, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 5, 1, 2, 1, NULL, NULL, 'Dinh_ky', '2026-11-13 06:00:00', 0.00, 12.50, 0.00, 0, 0.00, 0.00, 'Hoan_thanh', 'Đơn tự động theo Gói Rau Củ Gia Đình 3kg', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 5, 1, 2, NULL, 2, 3, 'Giao_bu', '2026-11-13 09:00:00', 0.00, 12.50, 0.00, 0, 0.00, 0.00, 'Hoan_thanh', 'Giao bù 1kg Cà chua Beef bị dập ở đơn #2', '2026-11-17 13:54:30', '2026-11-22 06:14:41'),
(5, 6, 3, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-20 20:51:36', 109510.00, 33.34, 66680.00, 0, 0.00, 176190.00, 'Cho_xac_nhan', NULL, '2026-11-20 13:51:36', '2026-11-20 13:51:36'),
(6, 6, 3, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-20 21:45:04', 58000.00, 33.34, 66680.00, 0, 0.00, 124680.00, 'Hoan_thanh', NULL, '2026-11-20 14:45:04', '2026-11-21 15:19:56'),
(7, 6, 3, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-20 21:53:18', 58000.00, 33.34, 66680.00, 0, 0.00, 124680.00, 'Hoan_thanh', NULL, '2026-11-20 14:53:18', '2026-11-21 15:19:59'),
(8, 6, 3, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-21 07:38:02', 58000.00, 33.34, 66680.00, 0, 0.00, 124680.00, 'Da_huy', NULL, '2026-11-21 00:38:02', '2026-11-21 00:40:25'),
(9, 6, 4, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-21 10:25:09', 58000.00, 8.73, 17460.00, 0, 0.00, 75460.00, 'Hoan_thanh', NULL, '2026-11-21 03:25:09', '2026-11-21 15:20:03'),
(10, 7, 5, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-21 10:51:53', 58000.00, 9.41, 18820.00, 0, 0.00, 76820.00, 'Cho_xac_nhan', NULL, '2026-11-21 03:51:53', '2026-11-21 03:51:53'),
(11, 7, 5, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-21 16:34:41', 58000.00, 9.41, 18820.00, 0, 0.00, 76820.00, 'Hoan_thanh', NULL, '2026-11-21 09:34:41', '2026-11-21 15:20:07'),
(12, 7, 6, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-21 16:36:28', 58000.00, 1.90, 3800.00, 0, 0.00, 61800.00, 'Hoan_thanh', NULL, '2026-11-21 09:36:28', '2026-11-21 15:20:11'),
(13, 7, 6, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-21 21:54:43', 116000.00, 1.90, 3800.00, 0, 0.00, 119800.00, 'Hoan_thanh', NULL, '2026-11-21 14:54:43', '2026-11-21 15:20:14'),
(14, 5, 1, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-22 13:10:16', 116000.00, 1.93, 5790.00, 0, 0.00, 121790.00, 'Hoan_thanh', NULL, '2026-11-22 06:10:16', '2026-11-22 06:20:24'),
(15, 6, 3, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-25 08:34:32', 38000.00, 4.35, 13050.00, 0, 0.00, 51050.00, 'Da_huy', NULL, '2026-11-25 01:34:32', '2026-11-25 01:34:43'),
(16, 6, 3, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-25 08:35:00', 38000.00, 4.35, 13050.00, 0, 0.00, 51050.00, 'Cho_thanh_toan', NULL, '2026-11-25 01:35:00', '2026-11-25 01:35:00'),
(17, 6, 3, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-25 08:37:51', 38000.00, 4.35, 13050.00, 0, 0.00, 51050.00, 'Cho_thanh_toan', NULL, '2026-11-25 01:37:51', '2026-11-25 01:37:51'),
(18, 6, 3, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-25 08:41:46', 38000.00, 4.35, 13050.00, 0, 0.00, 51050.00, 'Da_huy', NULL, '2026-11-25 01:41:46', '2026-11-28 00:39:00'),
(19, 6, 3, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-25 08:54:40', 58000.00, 4.35, 13050.00, 0, 0.00, 71050.00, 'Da_huy', NULL, '2026-11-25 01:54:40', '2026-11-28 00:39:00'),
(20, 6, 8, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-25 09:43:34', 0.00, 0.71, 2130.00, 0, 0.00, 2130.00, 'Da_huy', NULL, '2026-11-25 02:43:34', '2026-11-28 00:39:00'),
(21, 6, 8, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-25 09:46:38', 0.00, 0.71, 2130.00, 0, 0.00, 2130.00, 'Da_huy', NULL, '2026-11-25 02:46:38', '2026-11-28 00:39:00'),
(22, 6, 8, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-25 09:50:50', 0.00, 0.71, 2130.00, 0, 0.00, 2130.00, 'Da_huy', NULL, '2026-11-25 02:50:50', '2026-11-28 00:39:00'),
(23, 6, 3, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-25 10:04:17', 38000.00, 4.60, 13800.00, 0, 0.00, 51800.00, 'Da_huy', NULL, '2026-11-25 03:04:17', '2026-11-28 00:39:00'),
(24, 6, 3, 2, NULL, NULL, NULL, 'Mua_le', '2026-11-27 13:58:34', 48000.00, 4.62, 13860.00, 0, 0.00, 61860.00, 'Da_xac_nhan', NULL, '2026-11-27 06:58:34', '2026-11-27 06:59:50'),
(27, 8, 9, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-28 09:04:47', 28000.00, 9.41, 28230.00, 0, 0.00, 56230.00, 'Da_huy', NULL, '2026-11-28 02:04:47', '2026-11-28 02:05:11'),
(28, 8, 9, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-28 09:06:06', 25000.00, 9.41, 28230.00, 0, 0.00, 53230.00, 'Da_huy', NULL, '2026-11-28 02:06:06', '2026-11-28 02:06:21'),
(29, 8, 9, 2, NULL, NULL, 4, 'Mua_le', '2026-11-28 09:07:15', 25000.00, 9.41, 28230.00, 0, 0.00, 53230.00, 'Hoan_thanh', NULL, '2026-11-28 02:07:15', '2026-11-28 02:09:29'),
(30, 8, 9, 2, NULL, 29, 4, 'Giao_bu', '2026-11-28 09:10:23', 0.00, 9.41, 0.00, 0, 0.00, 0.00, 'Da_xac_nhan', 'Đơn giao bù khiếu nại #4 cho đơn gốc #29.', '2026-11-28 02:10:23', '2026-11-28 02:10:23'),
(31, 8, 9, NULL, NULL, NULL, NULL, 'Mua_le', '2026-11-28 09:31:15', 28000.00, 9.41, 28230.00, 0, 0.00, 56230.00, 'Cho_xac_nhan', NULL, '2026-11-28 02:31:15', '2026-11-28 02:31:31');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `giao_hang`
--

CREATE TABLE `giao_hang` (
  `Ma_giao_hang` bigint(20) UNSIGNED NOT NULL,
  `Ma_don_hang` bigint(20) UNSIGNED NOT NULL,
  `Ma_nhan_vien_dieu_phoi` bigint(20) UNSIGNED NOT NULL,
  `Don_vi_van_chuyen` varchar(100) DEFAULT NULL,
  `Ma_van_don` varchar(100) DEFAULT NULL,
  `Trang_thai` enum('Chuan_bi','Dang_giao','Giao_thanh_cong','Giao_that_bai') NOT NULL DEFAULT 'Chuan_bi',
  `Ngay_xuat_giao` datetime DEFAULT NULL,
  `Ngay_giao_thanh_cong` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `giao_hang`
--

INSERT INTO `giao_hang` (`Ma_giao_hang`, `Ma_don_hang`, `Ma_nhan_vien_dieu_phoi`, `Don_vi_van_chuyen`, `Ma_van_don`, `Trang_thai`, `Ngay_xuat_giao`, `Ngay_giao_thanh_cong`, `created_at`, `updated_at`) VALUES
(1, 1, 2, 'Ahamove Tươi Sống', 'AHA2026111201', 'Giao_thanh_cong', '2026-11-12 10:00:00', '2026-11-12 10:45:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 2, 2, 'Ahamove Tươi Sống', 'AHA2026111202', 'Giao_thanh_cong', '2026-11-12 15:00:00', '2026-11-12 15:50:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 3, 2, 'Đội Xe Lạnh Nội Bộ', 'XE2026111301', 'Giao_thanh_cong', '2026-11-13 07:30:00', '2026-11-13 08:40:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 4, 2, 'Ahamove Tươi Sống', 'AHA2026111302', 'Dang_giao', '2026-11-13 09:20:00', NULL, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(5, 24, 2, 'GrabExpress', 'avav', 'Chuan_bi', NULL, NULL, '2026-11-27 07:00:04', '2026-11-27 07:00:04'),
(6, 29, 2, 'Giao Hàng Tiết Kiệm (GHTK)', 'XF261128-29', 'Giao_thanh_cong', '2026-11-28 09:07:46', '2026-11-28 09:07:46', '2026-11-28 02:07:46', '2026-11-28 02:07:46');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `gio_hang`
--

CREATE TABLE `gio_hang` (
  `Ma_gio_hang` bigint(20) UNSIGNED NOT NULL,
  `Ma_nguoi_dung` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `gio_hang`
--

INSERT INTO `gio_hang` (`Ma_gio_hang`, `Ma_nguoi_dung`, `created_at`, `updated_at`) VALUES
(1, 5, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 6, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 7, '2026-11-21 03:48:24', '2026-11-21 03:48:24'),
(4, 8, '2026-11-28 01:13:33', '2026-11-28 01:13:33');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `goi_dinh_ky`
--

CREATE TABLE `goi_dinh_ky` (
  `Ma_goi` bigint(20) UNSIGNED NOT NULL,
  `Ten_goi` varchar(150) NOT NULL,
  `Mo_ta` text DEFAULT NULL,
  `Gia_goi` decimal(12,2) NOT NULL,
  `Ky_han_thang` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `Khoi_luong_moi_lan` decimal(10,2) NOT NULL,
  `Trang_thai` enum('Dang_mo','Tam_ngung') NOT NULL DEFAULT 'Dang_mo',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `goi_dinh_ky`
--

INSERT INTO `goi_dinh_ky` (`Ma_goi`, `Ten_goi`, `Mo_ta`, `Gia_goi`, `Ky_han_thang`, `Khoi_luong_moi_lan`, `Trang_thai`, `created_at`, `updated_at`) VALUES
(1, 'Gói Rau Củ Gia Đình 3kg (Giao 2 lần/tuần)', 'Cung cấp 3kg rau củ hữu cơ tươi mới mỗi lần giao vào Thứ Ba và Thứ Sáu hằng tuần (8 lần/tháng).', 5810.00, 1, 3.00, 'Dang_mo', '2026-11-17 13:54:30', '2026-11-28 00:54:23'),
(3, 'Gói Gia Đình ( Dinh Dưỡng 2)', 'Gói rau dinh dưỡng từ nhà màng, công nghệ Nhật Bản', 448000.00, 1, 4.00, 'Dang_mo', '2026-11-22 06:47:38', '2026-11-22 06:52:11');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `hinh_anh_nong_trai`
--

CREATE TABLE `hinh_anh_nong_trai` (
  `Ma_hinh_anh` bigint(20) UNSIGNED NOT NULL,
  `Ma_nong_trai` bigint(20) UNSIGNED NOT NULL,
  `Duong_dan` varchar(500) NOT NULL,
  `Mo_ta` varchar(255) DEFAULT NULL,
  `Thu_tu` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `hinh_anh_nong_trai`
--

INSERT INTO `hinh_anh_nong_trai` (`Ma_hinh_anh`, `Ma_nong_trai`, `Duong_dan`, `Mo_ta`, `Thu_tu`, `created_at`, `updated_at`) VALUES
(4, 1, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/farm-gallery/2026/11/38173149-95ad-45f6-b2c2-0f6675fa1c3e.webp', 'Công nghệ tưới tiêu tự động', 0, '2026-11-23 13:30:35', '2026-11-24 08:07:39'),
(5, 1, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/farm-gallery/2026/11/8549b721-efcd-474e-b060-7a4a00a6d788.webp', 'Công nghệ nhà kính', 1, '2026-11-23 13:30:35', '2026-11-24 08:07:39');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `hinh_anh_san_pham`
--

CREATE TABLE `hinh_anh_san_pham` (
  `Ma_hinh_anh` bigint(20) UNSIGNED NOT NULL,
  `Ma_san_pham` bigint(20) UNSIGNED NOT NULL,
  `Duong_dan` varchar(500) NOT NULL,
  `Mo_ta` varchar(255) DEFAULT NULL,
  `Thu_tu` int(11) NOT NULL DEFAULT 0,
  `La_anh_chinh` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `hinh_anh_san_pham`
--

INSERT INTO `hinh_anh_san_pham` (`Ma_hinh_anh`, `Ma_san_pham`, `Duong_dan`, `Mo_ta`, `Thu_tu`, `La_anh_chinh`, `created_at`, `updated_at`) VALUES
(5, 14, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/b040169b-0bfd-4792-9b4e-9f9e5e1db9d4.webp', NULL, 0, 1, '2026-11-23 07:32:17', '2026-11-23 07:32:17'),
(6, 14, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/547556a0-5c86-4e98-add1-9eb64724909a.webp', NULL, 1, 0, '2026-11-23 07:32:17', '2026-11-23 07:32:17'),
(7, 14, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/ee18e4f2-ccf0-461a-a56d-e6b01e2be62b.webp', NULL, 2, 0, '2026-11-23 07:32:17', '2026-11-23 07:32:17'),
(8, 5, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/559887d9-b82f-4847-934f-0a16e95daddf.webp', NULL, 0, 1, '2026-11-23 13:01:08', '2026-11-23 13:01:08'),
(9, 5, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/80383de1-2b2b-4dba-8e0e-fdd892bb55a5.webp', NULL, 1, 0, '2026-11-23 13:01:08', '2026-11-23 13:01:08'),
(10, 12, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/502e9bb4-84ae-4f5c-a8ad-14664240e569.jpg', NULL, 0, 1, '2026-11-28 00:40:54', '2026-11-28 00:40:54'),
(11, 12, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/e2ef0949-34d9-4098-b133-f8762775eaa1.jpg', NULL, 1, 0, '2026-11-28 00:40:54', '2026-11-28 00:40:54'),
(12, 16, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/e2640e6d-3bd2-44e4-9815-66825acd2c36.webp', NULL, 0, 1, '2026-11-28 00:41:47', '2026-11-28 00:41:47'),
(13, 16, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/1c45a13e-7f68-44cf-b730-4f6454dc64a9.jpg', NULL, 1, 0, '2026-11-28 00:41:47', '2026-11-28 00:41:47'),
(14, 15, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/ddf149be-77bc-4fc9-8c6d-912aefcd06d6.webp', NULL, 0, 1, '2026-11-28 00:42:33', '2026-11-28 00:42:33'),
(15, 15, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/c4f62805-7ee6-46bc-9c5a-11beb8cc78d5.jpg', NULL, 1, 0, '2026-11-28 00:42:33', '2026-11-28 00:42:33'),
(16, 11, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/b5acc76f-85c0-4c44-9fd9-2ef9eaeb1465.jpg', NULL, 0, 1, '2026-11-28 00:43:13', '2026-11-28 00:43:13'),
(17, 11, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/ae007962-b97c-459d-86fa-49e4b08a6faa.jpg', NULL, 1, 0, '2026-11-28 00:43:13', '2026-11-28 00:43:13'),
(18, 10, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/0a323901-2545-48db-abe6-a4cf0d02e0bf.jpg', NULL, 0, 1, '2026-11-28 00:44:23', '2026-11-28 00:44:23'),
(19, 9, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/401f83f3-483b-4cf9-8bb7-8465fffe722a.jpg', NULL, 0, 1, '2026-11-28 00:47:04', '2026-11-28 00:47:04'),
(20, 9, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/9bc9e219-7c93-46fd-b011-e207fb5aeda2.jpg', NULL, 1, 0, '2026-11-28 00:47:04', '2026-11-28 00:47:04'),
(21, 8, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/7c7f9e97-e823-4a43-9906-7b02182b8e17.jpg', NULL, 0, 1, '2026-11-28 00:47:46', '2026-11-28 00:47:46'),
(22, 8, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/387d5722-14bc-4a1e-bd30-9bbabedfb360.jpg', NULL, 1, 0, '2026-11-28 00:47:46', '2026-11-28 00:47:46'),
(23, 7, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/03695ccf-d39e-42bf-9803-90e72875ab2e.jpg', NULL, 0, 1, '2026-11-28 00:48:27', '2026-11-28 00:48:27'),
(24, 7, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/ca8f75ee-7b15-4804-9333-45be6399d2d4.jpg', NULL, 1, 0, '2026-11-28 00:48:27', '2026-11-28 00:48:27'),
(25, 6, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/9e130096-0c2a-429b-aa6f-90c3f33bb764.jpg', NULL, 0, 1, '2026-11-28 00:49:01', '2026-11-28 00:49:01'),
(26, 6, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/d2057ce5-2b88-4983-96f8-c0764a30589b.jpg', NULL, 1, 0, '2026-11-28 00:49:01', '2026-11-28 00:49:01'),
(27, 4, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/2d53e599-ed70-4d46-b058-ec63349d9627.jpg', NULL, 0, 1, '2026-11-28 00:49:35', '2026-11-28 00:49:35'),
(28, 4, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/ba867cba-7968-4028-b886-b2c4f5ffaee4.jpg', NULL, 1, 0, '2026-11-28 00:49:35', '2026-11-28 00:49:35'),
(29, 3, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/1808fd12-b9f9-4f61-af34-78a54dad6f5c.jpg', NULL, 0, 1, '2026-11-28 00:50:07', '2026-11-28 00:50:07'),
(30, 3, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/7d5557bf-df3f-4efc-bda6-974450dd1854.jpg', NULL, 1, 0, '2026-11-28 00:50:07', '2026-11-28 00:50:07'),
(31, 2, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/cdbf3d1d-6943-4d85-8e8f-f04e99afdcdb.jpg', NULL, 0, 1, '2026-11-28 00:50:47', '2026-11-28 00:50:47'),
(32, 2, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/3d48b078-433b-44bd-b40c-e0536c4205c6.jpg', NULL, 1, 0, '2026-11-28 00:50:47', '2026-11-28 00:50:47'),
(33, 1, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/4810c51d-5528-4954-b92f-907ecbeebdfe.jpg', NULL, 0, 1, '2026-11-28 00:51:44', '2026-11-28 00:51:44'),
(34, 1, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/cd225159-0575-45a8-b1fe-ae74114368a5.jpg', NULL, 1, 0, '2026-11-28 00:51:44', '2026-11-28 00:51:44');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `hoan_tien`
--

CREATE TABLE `hoan_tien` (
  `Ma_hoan_tien` bigint(20) UNSIGNED NOT NULL,
  `Ma_khieu_nai` bigint(20) UNSIGNED NOT NULL,
  `Ma_thanh_toan` bigint(20) UNSIGNED NOT NULL,
  `So_tien` decimal(12,2) NOT NULL,
  `Trang_thai` enum('Cho_xu_ly','Thanh_cong','That_bai') NOT NULL DEFAULT 'Cho_xu_ly',
  `Ngay_hoan` datetime DEFAULT NULL,
  `Ma_giao_dich_hoan_tham_chieu_cu` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `hoan_tien`
--

INSERT INTO `hoan_tien` (`Ma_hoan_tien`, `Ma_khieu_nai`, `Ma_thanh_toan`, `So_tien`, `Trang_thai`, `Ngay_hoan`, `Ma_giao_dich_hoan_tham_chieu_cu`, `created_at`, `updated_at`) VALUES
(1, 2, 2, 20000.00, 'Thanh_cong', '2026-11-12 18:20:00', 'APIPAY_REFUND_20261112_001', '2026-11-17 13:54:30', '2026-11-17 13:54:30');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `ket_qua_kiem_dinh`
--

CREATE TABLE `ket_qua_kiem_dinh` (
  `Ma_kiem_dinh` bigint(20) UNSIGNED NOT NULL,
  `Ma_nong_trai` bigint(20) UNSIGNED NOT NULL,
  `Loai_mau` enum('Dat','Nuoc') NOT NULL,
  `Ngay_kiem_dinh` date NOT NULL,
  `Ket_qua` varchar(255) NOT NULL,
  `Tep_scan` varchar(500) NOT NULL,
  `Ghi_chu` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `ket_qua_kiem_dinh`
--

INSERT INTO `ket_qua_kiem_dinh` (`Ma_kiem_dinh`, `Ma_nong_trai`, `Loai_mau`, `Ngay_kiem_dinh`, `Ket_qua`, `Tep_scan`, `Ghi_chu`, `created_at`, `updated_at`) VALUES
(1, 1, 'Dat', '2026-10-01', 'Đạt chuẩn QCVN 03-MT:2015/BTNMT - Không tồn dư kim loại nặng', '/uploads/labs/kiem_dinh_dat_q4_2026.pdf', 'Kiểm định mẫu đất định kỳ Quý IV/2026', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 1, 'Nuoc', '2026-10-01', 'Đạt chuẩn QCVN 08-MT:2015/BTNMT - Nguồn nước tưới sạch', '/uploads/labs/kiem_dinh_nuoc_q4_2026.pdf', 'Mẫu nước giếng khoan đã qua lọc RO', '2026-11-17 13:54:30', '2026-11-17 13:54:30');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `khieu_nai`
--

CREATE TABLE `khieu_nai` (
  `Ma_khieu_nai` bigint(20) UNSIGNED NOT NULL,
  `Ma_don_hang` bigint(20) UNSIGNED NOT NULL,
  `Ma_nguoi_dung` bigint(20) UNSIGNED NOT NULL,
  `Ma_nhan_vien_xu_ly` bigint(20) UNSIGNED DEFAULT NULL,
  `Ly_do` varchar(255) NOT NULL,
  `Mo_ta_chi_tiet` text NOT NULL,
  `Hinh_thuc_xu_ly` enum('Chua_xac_dinh','Hoan_tien','Giao_bu','Tu_choi') NOT NULL DEFAULT 'Chua_xac_dinh',
  `Trang_thai` enum('Cho_xu_ly','Dang_xu_ly','Da_giai_quyet','Tu_choi') NOT NULL DEFAULT 'Cho_xu_ly',
  `Ngay_xu_ly` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `khieu_nai`
--

INSERT INTO `khieu_nai` (`Ma_khieu_nai`, `Ma_don_hang`, `Ma_nguoi_dung`, `Ma_nhan_vien_xu_ly`, `Ly_do`, `Mo_ta_chi_tiet`, `Hinh_thuc_xu_ly`, `Trang_thai`, `Ngay_xu_ly`, `created_at`, `updated_at`) VALUES
(1, 2, 5, 2, 'Sản phẩm bị dập nát khi vận chuyển', 'Có 1kg cà chua Beef ở đáy hộp bị dập nát do chèn ép.', 'Giao_bu', 'Da_giai_quyet', '2026-11-12 17:00:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 1, 5, 2, 'Thiếu 1 bó rau tặng kèm chương trình', 'Khách phản hồi thiếu phần quà dùng thử và đề nghị hoàn một phần tiền.', 'Hoan_tien', 'Da_giai_quyet', '2026-11-12 18:15:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 4, 5, NULL, 'Chất lượng không đúng mô tả', 'fffffffffffffffff', 'Chua_xac_dinh', 'Cho_xu_ly', NULL, '2026-11-22 06:14:41', '2026-11-22 06:14:41'),
(4, 29, 8, 2, 'Sản phẩm bị hư hỏng', 'b aghrerha', 'Giao_bu', 'Da_giai_quyet', '2026-11-28 09:10:23', '2026-11-28 02:09:29', '2026-11-28 02:10:23');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `lich_giao_dinh_ky`
--

CREATE TABLE `lich_giao_dinh_ky` (
  `Ma_lich_giao` bigint(20) UNSIGNED NOT NULL,
  `Ma_dang_ky` bigint(20) UNSIGNED NOT NULL,
  `Thu_trong_tuan` tinyint(3) UNSIGNED NOT NULL,
  `Khung_gio_giao` varchar(50) DEFAULT NULL,
  `Trang_thai` enum('Hoat_dong','Tam_ngung') NOT NULL DEFAULT 'Hoat_dong',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `lich_giao_dinh_ky`
--

INSERT INTO `lich_giao_dinh_ky` (`Ma_lich_giao`, `Ma_dang_ky`, `Thu_trong_tuan`, `Khung_gio_giao`, `Trang_thai`, `created_at`, `updated_at`) VALUES
(1, 1, 3, '08:00 - 10:00', 'Hoat_dong', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 1, 6, '08:00 - 10:00', 'Hoat_dong', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 2, 1, '08:00 - 10:00', 'Tam_ngung', '2026-11-21 15:46:21', '2026-11-22 04:37:14');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `lo_canh_tac`
--

CREATE TABLE `lo_canh_tac` (
  `Ma_lo_canh_tac` bigint(20) UNSIGNED NOT NULL,
  `Ma_mua_vu` bigint(20) UNSIGNED NOT NULL,
  `Ma_san_pham` bigint(20) UNSIGNED NOT NULL,
  `Ten_lo` varchar(150) NOT NULL,
  `Dien_tich` decimal(10,2) DEFAULT NULL,
  `Ngay_gieo_trong` date NOT NULL,
  `Trang_thai` enum('Dang_canh_tac','Da_thu_hoach') NOT NULL DEFAULT 'Dang_canh_tac',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `lo_canh_tac`
--

INSERT INTO `lo_canh_tac` (`Ma_lo_canh_tac`, `Ma_mua_vu`, `Ma_san_pham`, `Ten_lo`, `Dien_tich`, `Ngay_gieo_trong`, `Trang_thai`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 'Lô A01 - Xà lách Romaine', 1200.00, '2026-10-01', 'Da_thu_hoach', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 1, 2, 'Lô A02 - Cà chua Beef', 1500.00, '2026-09-20', 'Da_thu_hoach', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 1, 3, 'Lô A03 - Cải bó xôi Baby', 800.00, '2026-10-12', 'Da_thu_hoach', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 1, 5, 'Lô A04 - Cà rốt Baby', 1000.00, '2026-09-25', 'Da_thu_hoach', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(5, 2, 7, 'Lô B01 - Cải Kale hữu cơ', 900.00, '2026-10-18', 'Da_thu_hoach', '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(6, 2, 8, 'Lô B02 - Rau muống nước hữu cơ', 700.00, '2026-10-20', 'Da_thu_hoach', '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(7, 2, 5, 'eeeeeeeeee', 333.00, '2026-11-16', 'Da_thu_hoach', '2026-11-17 08:03:41', '2026-11-24 06:56:45'),
(8, 2, 10, 'Lô B04 - Dưa leo Baby nhà màng', 1100.00, '2026-10-10', 'Da_thu_hoach', '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(9, 2, 11, 'Lô B05 - Bí đỏ Nhật hữu cơ', 1400.00, '2026-09-18', 'Da_thu_hoach', '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(10, 2, 12, 'Lô B06 - Khoai lang mật Đà Lạt', 1300.00, '2026-09-15', 'Da_thu_hoach', '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(11, 2, 13, 'Lô B07 - Dâu tây giống Nhật', 950.00, '2026-09-22', 'Da_thu_hoach', '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(12, 2, 14, 'Lô B08 - Cà chua bi mật', 1000.00, '2026-10-05', 'Da_thu_hoach', '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(13, 2, 15, 'Lô B09 - Hành lá hữu cơ', 500.00, '2026-10-24', 'Da_thu_hoach', '2026-11-18 13:00:07', '2026-11-18 13:00:07');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `lo_hang`
--

CREATE TABLE `lo_hang` (
  `Ma_lo_hang` bigint(20) UNSIGNED NOT NULL,
  `Ma_lo_canh_tac` bigint(20) UNSIGNED NOT NULL,
  `Ma_nhan_vien_phu_trach` bigint(20) UNSIGNED NOT NULL,
  `Ngay_thu_hoach` date NOT NULL,
  `Han_su_dung` date NOT NULL,
  `So_luong_thu_hoach` decimal(10,2) NOT NULL,
  `So_luong_con_lai` decimal(10,2) NOT NULL,
  `Trang_thai` enum('Con_hang','Sap_het_han','Het_hang','Da_huy') NOT NULL DEFAULT 'Con_hang',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `lo_hang`
--

INSERT INTO `lo_hang` (`Ma_lo_hang`, `Ma_lo_canh_tac`, `Ma_nhan_vien_phu_trach`, `Ngay_thu_hoach`, `Han_su_dung`, `So_luong_thu_hoach`, `So_luong_con_lai`, `Trang_thai`, `created_at`, `updated_at`) VALUES
(1, 1, 3, '2026-11-10', '2026-11-30', 100.00, 1.00, 'Sap_het_han', '2026-11-17 13:54:30', '2026-11-28 02:10:23'),
(2, 1, 3, '2026-11-13', '2026-11-30', 150.00, 149.00, 'Sap_het_han', '2026-11-17 13:54:30', '2026-11-28 01:00:01'),
(3, 2, 4, '2026-11-11', '2026-11-30', 120.00, 113.00, 'Sap_het_han', '2026-11-17 13:54:30', '2026-11-28 01:00:01'),
(4, 3, 3, '2026-11-12', '2026-11-30', 80.00, 76.00, 'Sap_het_han', '2026-11-17 13:54:30', '2026-11-28 02:31:15'),
(5, 4, 4, '2026-11-12', '2026-11-25', 200.00, 0.00, 'Da_huy', '2026-11-17 13:54:30', '2026-11-28 01:00:01'),
(6, 5, 3, '2026-11-15', '2026-11-30', 90.00, 86.00, 'Sap_het_han', '2026-11-18 13:00:07', '2026-11-28 01:00:01'),
(7, 6, 3, '2026-11-16', '2026-11-26', 110.00, 0.00, 'Da_huy', '2026-11-18 13:00:07', '2026-11-28 01:00:01'),
(8, 7, 3, '2026-11-16', '2026-11-27', 130.00, 0.00, 'Da_huy', '2026-11-18 13:00:07', '2026-11-28 01:00:01'),
(9, 8, 4, '2026-11-15', '2026-11-26', 140.00, 0.00, 'Da_huy', '2026-11-18 13:00:07', '2026-11-28 01:00:01'),
(10, 9, 4, '2026-11-14', '2026-12-24', 180.00, 175.00, 'Con_hang', '2026-11-18 13:00:07', '2026-11-23 14:10:36'),
(11, 10, 4, '2026-11-14', '2026-12-29', 160.00, 153.00, 'Con_hang', '2026-11-18 13:00:07', '2026-11-27 06:58:34'),
(12, 11, 4, '2026-11-17', '2026-11-25', 65.00, 0.00, 'Da_huy', '2026-11-18 13:00:07', '2026-11-28 01:00:01'),
(13, 12, 4, '2026-11-16', '2026-11-25', 95.00, 0.00, 'Da_huy', '2026-11-18 13:00:07', '2026-11-28 01:00:01'),
(14, 13, 3, '2026-11-17', '2026-11-21', 75.00, 0.00, 'Da_huy', '2026-11-18 13:00:07', '2026-11-24 05:43:01'),
(15, 7, 3, '2026-11-24', '2026-12-08', 125.00, 125.00, 'Con_hang', '2026-11-24 06:56:45', '2026-11-24 06:56:45'),
(17, 1, 3, '2026-11-26', '2026-12-05', 20.00, 20.00, 'Con_hang', '2026-11-26 14:53:16', '2026-11-26 14:53:16'),
(18, 1, 3, '2026-11-26', '2026-12-10', 20.00, 20.00, 'Con_hang', '2026-11-26 14:56:57', '2026-11-26 15:03:12'),
(19, 1, 3, '2026-11-26', '2026-12-10', 20.00, 0.00, 'Da_huy', '2026-11-26 15:47:57', '2026-11-26 15:49:46');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `ma_qr_truy_xuat`
--

CREATE TABLE `ma_qr_truy_xuat` (
  `Ma_qr` bigint(20) UNSIGNED NOT NULL,
  `Ma_lo_hang` bigint(20) UNSIGNED NOT NULL,
  `Ma_nhan_vien_tao` bigint(20) UNSIGNED DEFAULT NULL,
  `Chuoi_ma_qr` varchar(100) NOT NULL,
  `Duong_dan_anh_qr` varchar(500) NOT NULL,
  `So_luot_quet` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `ma_qr_truy_xuat`
--

INSERT INTO `ma_qr_truy_xuat` (`Ma_qr`, `Ma_lo_hang`, `Ma_nhan_vien_tao`, `Chuoi_ma_qr`, `Duong_dan_anh_qr`, `So_luot_quet`, `created_at`, `updated_at`) VALUES
(1, 1, 3, 'QR-LH20261110-A01', '/uploads/qr/qr_lh_1.png', 48, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 2, 3, 'QR-LH20261113-A01B', '/uploads/qr/qr_lh_2.png', 12, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 3, 4, 'QR-LH20261111-A02', '/uploads/qr/qr_lh_3.png', 35, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 4, 3, 'QR-LH20261112-A03', '/uploads/qr/qr_lh_4.png', 19, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(5, 5, 4, 'QR-LH20261112-A04', '/uploads/qr/qr_lh_5.png', 27, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(6, 6, 3, 'QR-LH20261115-B01', '/uploads/qr/qr_lh_6.png', 14, '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(7, 7, 3, 'QR-LH20261116-B02', '/uploads/qr/qr_lh_7.png', 9, '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(8, 8, 3, 'QR-LH20261116-B03', '/uploads/qr/qr_lh_8.png', 11, '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(9, 9, 4, 'QR-LH20261115-B04', '/uploads/qr/qr_lh_9.png', 22, '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(10, 10, 4, 'QR-LH20261114-B05', '/uploads/qr/qr_lh_10.png', 16, '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(11, 11, 4, 'QR-LH20261114-B06', '/uploads/qr/qr_lh_11.png', 18, '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(12, 12, 4, 'QR-LH20261117-B07', '/uploads/qr/qr_lh_12.png', 31, '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(13, 13, 4, 'QR-LH20261116-B08', '/uploads/qr/qr_lh_13.png', 34, '2026-11-18 13:00:07', '2026-11-23 07:46:03'),
(14, 14, 3, 'QR-LH20261117-B09', '/uploads/qr/qr_lh_14.png', 7, '2026-11-18 13:00:07', '2026-11-18 13:00:07'),
(15, 15, 3, 'QR-LH20261124-P7-015', '/uploads/qr/qr_lh_15.png', 0, '2026-11-24 06:56:45', '2026-11-24 06:56:45'),
(16, 17, 3, 'QR-LH20261126-P1-017', '/uploads/qr/qr_lh_17.png', 0, '2026-11-26 14:53:16', '2026-11-26 14:53:16'),
(17, 18, 3, 'QR-LH20261126-P1-018', '/uploads/qr/qr_lh_18.png', 0, '2026-11-26 14:56:57', '2026-11-26 14:56:57'),
(18, 19, 3, 'QR-LH20261126-P1-019', '/uploads/qr/qr_lh_19.png', 0, '2026-11-26 15:47:57', '2026-11-26 15:47:57');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_11_17_043908_create_rbac_and_users_domain_tables', 1),
(5, '2026_11_17_044048_create_farm_and_catalog_domain_tables', 1),
(6, '2026_11_17_044107_create_cultivation_batches_and_inventory_domain_tables', 1),
(7, '2026_11_17_044130_create_cart_subscriptions_and_flash_sales_domain_tables', 1),
(8, '2026_11_17_044149_create_orders_payments_delivery_and_complaints_domain_tables', 1),
(9, '2026_11_17_044154_create_database_performance_functions', 1),
(10, '2026_11_17_052528_create_laravel_system_tables', 1),
(11, '2026_11_18_201513_add_trang_thai_to_danh_muc_table', 2),
(12, '2026_11_19_010000_add_idempotency_key_to_dang_ky_goi_table', 3),
(13, '2026_11_19_020000_add_reward_point_conversion_setting', 4),
(14, '2026_11_22_000000_create_hinh_anh_san_pham_table', 5),
(15, '2026_11_22_000001_add_la_anh_chinh_to_hinh_anh_san_pham_table', 6),
(16, '2026_11_23_000000_add_cod_payment_method', 7),
(17, '2026_11_23_000001_add_sales_order_filter_index', 7);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `mua_vu`
--

CREATE TABLE `mua_vu` (
  `Ma_mua_vu` bigint(20) UNSIGNED NOT NULL,
  `Ma_nong_trai` bigint(20) UNSIGNED NOT NULL DEFAULT 1,
  `Ten_mua_vu` varchar(150) NOT NULL,
  `Ngay_bat_dau` date NOT NULL,
  `Ngay_ket_thuc` date DEFAULT NULL,
  `Trang_thai` enum('Dang_dien_ra','Da_ket_thuc') NOT NULL DEFAULT 'Dang_dien_ra',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `mua_vu`
--

INSERT INTO `mua_vu` (`Ma_mua_vu`, `Ma_nong_trai`, `Ten_mua_vu`, `Ngay_bat_dau`, `Ngay_ket_thuc`, `Trang_thai`, `created_at`, `updated_at`) VALUES
(1, 1, 'Vụ Thu Đông 2026 - Khu Nhà Màng A', '2026-09-15', '2026-12-30', 'Da_ket_thuc', '2026-11-17 13:54:30', '2026-11-24 06:41:40'),
(2, 1, 'Vụ Đông Xuân 2026 - Khu Vườn Hữu Cơ B', '2026-10-15', '2027-02-15', 'Dang_dien_ra', '2026-11-17 13:54:30', '2026-11-17 08:00:15'),
(4, 1, 'thu xuân', '2026-11-11', '2026-12-30', 'Dang_dien_ra', '2026-11-18 08:02:06', '2026-11-18 08:02:06');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `nguoi_dung`
--

CREATE TABLE `nguoi_dung` (
  `Ma_nguoi_dung` bigint(20) UNSIGNED NOT NULL,
  `Ma_vai_tro` bigint(20) UNSIGNED NOT NULL,
  `Ho_ten` varchar(150) NOT NULL,
  `Email` varchar(150) NOT NULL,
  `So_dien_thoai` varchar(15) DEFAULT NULL,
  `Mat_khau_ma_hoa` varchar(255) NOT NULL,
  `Trang_thai` enum('Hoat_dong','Khoa') NOT NULL DEFAULT 'Hoat_dong',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `nguoi_dung`
--

INSERT INTO `nguoi_dung` (`Ma_nguoi_dung`, `Ma_vai_tro`, `Ho_ten`, `Email`, `So_dien_thoai`, `Mat_khau_ma_hoa`, `Trang_thai`, `created_at`, `updated_at`) VALUES
(1, 1, 'Nguyễn Minh Quản Trị', 'admin@com.vn', '0901000001', '$2y$12$IotGCL61XXZ5OEEAXaBuR.Iat2XYs3B0DJ3fpINJkoB4uiv5CbIua', 'Hoat_dong', '2026-11-17 13:54:30', '2026-11-22 05:58:09'),
(2, 2, 'Trần Thị Thu Hà (Sales)', 'sales.ha@nongsansach.vn', '0901000002', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Hoat_dong', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 3, 'Lê Văn Nông (Farm Staff)', 'farm.nong@nongsansach.vn', '0901000003', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Hoat_dong', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 3, 'Phạm Hoàng Kỹ Thuật (Farm Staff)', 'farm.kythuat@nongsansach.vn', '0901000004', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Hoat_dong', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(5, 4, 'Đặng Ngọc Anh', 'ngocanh@gmail.com', '0912345678', '$2y$12$g9muz4cwLo6WHNttJlrXd.n/LOCq5/76f.e.NLmMtkLt6I3zufV2u', 'Hoat_dong', '2026-11-17 13:54:30', '2026-11-22 06:08:45'),
(6, 4, 'Võ Quốc Bảo', 'quocbao.khach@gmail.com', '0987654321', '$2y$12$zL3wem25rYt.t2KRz8pPQe8ejGvSTODVpGb81HY90W/b6zj7lpZRq', 'Hoat_dong', '2026-11-17 13:54:30', '2026-11-18 14:54:52'),
(7, 4, 'Nguyễn Hoài Linh', 'nhl@gmail.com', '0838426870', '$2y$12$sk9zudJysy/31UPOFFQuV.CiV9FsKRgtBs0sT6mHydJV56y0iOS2u', 'Hoat_dong', '2026-11-21 03:48:20', '2026-11-21 03:48:20'),
(8, 4, 'Lê Minh Quân', 'quan@gmail.com', '0123456789', '$2y$12$X1KVMk2dkFqUhZWdL4PPIO8aNvaN2j1HRS7entSitOF3IY9tpUlbO', 'Hoat_dong', '2026-11-28 01:13:31', '2026-11-28 02:06:41');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `nhat_ky_canh_tac`
--

CREATE TABLE `nhat_ky_canh_tac` (
  `Ma_nhat_ky` bigint(20) UNSIGNED NOT NULL,
  `Ma_lo_canh_tac` bigint(20) UNSIGNED NOT NULL,
  `Ma_nhan_vien` bigint(20) UNSIGNED NOT NULL,
  `Loai_hoat_dong` enum('Gieo_hat','Bon_phan','Tuoi_tieu','Thu_hoach','Khac') NOT NULL,
  `Thoi_gian_thuc_hien` datetime NOT NULL,
  `Noi_dung` text NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `nhat_ky_canh_tac`
--

INSERT INTO `nhat_ky_canh_tac` (`Ma_nhat_ky`, `Ma_lo_canh_tac`, `Ma_nhan_vien`, `Loai_hoat_dong`, `Thoi_gian_thuc_hien`, `Noi_dung`, `created_at`, `updated_at`) VALUES
(1, 1, 3, 'Gieo_hat', '2026-10-01 07:30:00', 'Gieo hạt giống xà lách Romaine F1 lên khay xơ dừa đã xử lý vi sinh.', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 1, 3, 'Bon_phan', '2026-10-15 08:00:00', 'Bón phân trùn quế hữu cơ và bổ sung dịch chuối ủ vi sinh.', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 1, 3, 'Tuoi_tieu', '2026-10-28 06:30:00', 'Tưới phun sương tự động bằng nước đạt chuẩn QCVN.', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 1, 3, 'Thu_hoach', '2026-11-10 05:30:00', 'Thu hoạch đợt 1 đạt 100 kg xà lách tươi chuẩn loại 1.', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(5, 2, 4, 'Bon_phan', '2026-10-10 09:00:00', 'Bón phân hữu cơ vi sinh kết hợp chế phẩm nấm đối kháng Trichoderma.', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(6, 2, 4, 'Thu_hoach', '2026-11-11 06:00:00', 'Thu hoạch 120 kg cà chua Beef chín đỏ tự nhiên.', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(7, 7, 4, 'Gieo_hat', '2026-11-18 15:39:00', 'rrrrrrrrrrr', '2026-11-18 08:41:06', '2026-11-18 08:41:06'),
(8, 1, 4, 'Tuoi_tieu', '2026-11-18 15:49:00', 'sssssssssssssss', '2026-11-18 08:50:13', '2026-11-18 08:50:13'),
(9, 7, 3, 'Thu_hoach', '2026-11-24 13:56:45', 'Thu hoạch lứa đầu tiên', '2026-11-24 06:56:45', '2026-11-24 06:56:45');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `nong_trai`
--

CREATE TABLE `nong_trai` (
  `Ma_nong_trai` bigint(20) UNSIGNED NOT NULL,
  `Ten_nong_trai` varchar(200) NOT NULL,
  `Dia_chi` varchar(255) NOT NULL,
  `Vi_do` decimal(10,7) NOT NULL,
  `Kinh_do` decimal(10,7) NOT NULL,
  `Cau_chuyen_thuong_hieu` text DEFAULT NULL,
  `Triet_ly_canh_tac` text DEFAULT NULL,
  `Ho_so_nang_luc` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `nong_trai`
--

INSERT INTO `nong_trai` (`Ma_nong_trai`, `Ten_nong_trai`, `Dia_chi`, `Vi_do`, `Kinh_do`, `Cau_chuyen_thuong_hieu`, `Triet_ly_canh_tac`, `Ho_so_nang_luc`, `created_at`, `updated_at`) VALUES
(1, 'Nông Trại Xanh Thành Phố Hồ Chí Minh', 'Trường cao Đẳng Kỹ Thuật cao Thắng', 10.7717187, 106.7013128, 'Khởi nguồn từ mong muốn mang nông sản sạch, tươi ngon trọn vẹn dưỡng chất từ trang trại đến gian bếp mỗi gia đình trong thời gian ngắn nhất sau khi thu hoạch.\r\nĐược xây dựng từ niềm đam mê làm nông bền vững, chúng tôi kết nối trực tiếp vùng canh tác xanh với bữa ăn hằng ngày, giữ trọn vị tự nhiên và sự an tâm cho người tiêu dùng.\r\nMỗi bó rau, trái ngọt đều mang theo tâm huyết của người trồng, rút ngắn hành trình từ lúc hái xuống đến khi lên mâm để bữa cơm gia đình luôn tươi mới và lành mạnh.', 'Canh tác thuận tự nhiên: Không thuốc bảo vệ thực vật hóa học, không phân bón hóa học, không chất kích thích sinh trưởng, không giống biến đổi gen, không chất bảo quản, không thuốc trừ cỏ.', 'Vùng trồng rộng 8 ha ứng dụng nhà màng và tưới nhỏ giọt tự động, quy trình sản xuất được kiểm soát chặt chẽ và truy xuất nguồn gốc rõ ràng theo từng lô thu hoạch.', '2026-11-17 13:54:30', '2026-11-24 08:07:39');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` text NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `personal_access_tokens`
--

INSERT INTO `personal_access_tokens` (`id`, `tokenable_type`, `tokenable_id`, `name`, `token`, `abilities`, `last_used_at`, `expires_at`, `created_at`, `updated_at`) VALUES
(17, 'App\\Models\\NguoiDung', 7, 'auth_token', 'e0b7f0fea7dc29e6ba8f38441a59fa37094a0a8e4ac693b9fe9b974fbecf5a12', '[\"*\"]', '2026-11-21 09:37:41', NULL, '2026-11-21 03:50:01', '2026-11-21 09:37:41'),
(54, 'App\\Models\\NguoiDung', 3, 'auth_token', 'f51b8f417fe2434e32fd6dea114d6323161ebb287cd84ee8c3b3c39cb37bd1a1', '[\"*\"]', '2026-11-25 01:04:15', NULL, '2026-11-24 09:30:45', '2026-11-25 01:04:15'),
(56, 'App\\Models\\NguoiDung', 3, 'auth_token', 'ffff83d1d58433d31ca9db906e577eae7d6612804a69a62eec1d857546daed92', '[\"*\"]', NULL, NULL, '2026-11-26 14:40:59', '2026-11-26 14:40:59'),
(57, 'App\\Models\\NguoiDung', 3, 'auth_token', '83f7264c32454b3c69e713d96ea5486e0d336dcac090755cf7fb75e9d634a2b7', '[\"*\"]', NULL, NULL, '2026-11-26 14:47:48', '2026-11-26 14:47:48'),
(58, 'App\\Models\\NguoiDung', 3, 'auth_token', 'dd4b2c2c49aa04f41cd2d4dfa08c81c77e7d95c588b787224f4d0d8d92e08a86', '[\"*\"]', '2026-11-26 15:06:29', NULL, '2026-11-26 14:49:37', '2026-11-26 15:06:29'),
(61, 'App\\Models\\NguoiDung', 6, 'auth_token', 'a355178b77d1f45cfb93afa15de82fdc9f8a6c2e88db04ca5fc04884d703cb8a', '[\"*\"]', '2026-11-26 16:12:58', NULL, '2026-11-26 16:10:16', '2026-11-26 16:12:58'),
(62, 'App\\Models\\NguoiDung', 2, 'auth_token', 'c41db8a83754c2c69a6088482b62b5f240f3e39b095d48cbf63088ca4a6e655f', '[\"*\"]', NULL, NULL, '2026-11-26 16:14:10', '2026-11-26 16:14:10'),
(63, 'App\\Models\\NguoiDung', 2, 'auth_token', 'd3e44b01130730f47da661953e5aac4c0e578dab2b8e814ac5f76dedeab1e1d1', '[\"*\"]', '2026-11-26 16:14:56', NULL, '2026-11-26 16:14:15', '2026-11-26 16:14:56'),
(67, 'App\\Models\\NguoiDung', 1, 'auth_token', '613533c45a0f529646feba94b6929722cfc0ae6250ed66ceab47b1bf6c9f718e', '[\"*\"]', '2026-11-27 06:42:25', NULL, '2026-11-27 05:51:33', '2026-11-27 06:42:25'),
(68, 'App\\Models\\NguoiDung', 2, 'auth_token', 'da243a85cca2210b2e3ac177795efcbbbab8896e2ac26c3f9d1f2bb6b5a8c232', '[\"*\"]', '2026-11-27 07:00:05', NULL, '2026-11-27 06:54:45', '2026-11-27 07:00:05'),
(69, 'App\\Models\\NguoiDung', 6, 'auth_token', 'e15eeeedd1a7d296d1690c494ff75a00ee39fa72b609658cf6180c3aaf6023d4', '[\"*\"]', '2026-11-27 06:59:11', NULL, '2026-11-27 06:56:44', '2026-11-27 06:59:11'),
(70, 'App\\Models\\NguoiDung', 1, 'auth_token', '514107fa987a6b566c6f87a4a150fd83c9246a746e182453567967d9d16ae15b', '[\"*\"]', '2026-11-28 01:36:17', NULL, '2026-11-28 00:39:46', '2026-11-28 01:36:17'),
(71, 'App\\Models\\NguoiDung', 2, 'auth_token', '4a330bfb12974fa5cdb26b74100dfc84f6faf46a4644b0230fc3e66c89c69c0d', '[\"*\"]', '2026-11-28 02:10:24', NULL, '2026-11-28 00:56:22', '2026-11-28 02:10:24'),
(72, 'App\\Models\\NguoiDung', 3, 'auth_token', '028e32b8b9eace6a6d43ee3d3c0eacf7ca54d2a34413f54db9fc560e70790a57', '[\"*\"]', '2026-11-28 02:34:10', NULL, '2026-11-28 00:57:28', '2026-11-28 02:34:10'),
(76, 'App\\Models\\NguoiDung', 8, 'auth_token', '069aec8b7d50a85d3c1fea9d265b919d9f7a82dedbf2c53da8d2ae782dfe439d', '[\"*\"]', '2026-11-28 02:48:23', NULL, '2026-11-28 02:47:49', '2026-11-28 02:48:23');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `phan_bo_lo_hang`
--

CREATE TABLE `phan_bo_lo_hang` (
  `Ma_phan_bo` bigint(20) UNSIGNED NOT NULL,
  `Ma_ct_don_hang` bigint(20) UNSIGNED NOT NULL,
  `Ma_lo_hang` bigint(20) UNSIGNED NOT NULL,
  `So_luong_xuat` decimal(10,2) NOT NULL,
  `Ngay_xuat_kho` datetime NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `phan_bo_lo_hang`
--

INSERT INTO `phan_bo_lo_hang` (`Ma_phan_bo`, `Ma_ct_don_hang`, `Ma_lo_hang`, `So_luong_xuat`, `Ngay_xuat_kho`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 2.00, '2026-11-12 09:30:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 2, 3, 3.00, '2026-11-12 09:30:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 3, 3, 2.00, '2026-11-12 14:35:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 4, 5, 2.00, '2026-11-12 14:35:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(5, 5, 3, 1.00, '2026-11-13 06:30:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(6, 6, 4, 1.00, '2026-11-13 06:30:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(7, 7, 5, 1.00, '2026-11-13 06:30:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(8, 8, 3, 1.00, '2026-11-13 09:10:00', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(9, 17, 13, 1.00, '2026-11-21 16:34:41', '2026-11-21 09:34:41', '2026-11-21 09:34:41'),
(10, 18, 13, 1.00, '2026-11-21 16:36:28', '2026-11-21 09:36:28', '2026-11-21 09:36:28'),
(11, 19, 13, 2.00, '2026-11-21 21:54:43', '2026-11-21 14:54:43', '2026-11-21 14:54:43'),
(12, 20, 13, 2.00, '2026-11-22 13:10:16', '2026-11-22 06:10:16', '2026-11-22 06:10:16'),
(13, 21, 5, 1.00, '2026-11-25 08:34:32', '2026-11-25 01:34:32', '2026-11-25 01:34:32'),
(14, 22, 5, 1.00, '2026-11-25 08:35:00', '2026-11-25 01:35:00', '2026-11-25 01:35:00'),
(15, 23, 5, 1.00, '2026-11-25 08:37:51', '2026-11-25 01:37:51', '2026-11-25 01:37:51'),
(16, 24, 5, 1.00, '2026-11-25 08:41:46', '2026-11-25 01:41:46', '2026-11-25 01:41:46'),
(17, 25, 13, 1.00, '2026-11-25 08:54:40', '2026-11-25 01:54:40', '2026-11-25 01:54:40'),
(18, 26, 1, 1.00, '2026-11-25 09:43:34', '2026-11-25 02:43:34', '2026-11-25 02:43:34'),
(19, 27, 1, 1.00, '2026-11-25 09:46:38', '2026-11-25 02:46:38', '2026-11-25 02:46:38'),
(20, 28, 1, 1.00, '2026-11-25 09:50:50', '2026-11-25 02:50:50', '2026-11-25 02:50:50'),
(21, 29, 5, 1.00, '2026-11-25 10:04:17', '2026-11-25 03:04:17', '2026-11-25 03:04:17'),
(22, 30, 11, 1.00, '2026-11-27 13:58:34', '2026-11-27 06:58:34', '2026-11-27 06:58:34'),
(25, 33, 4, 1.00, '2026-11-28 09:04:47', '2026-11-28 02:04:47', '2026-11-28 02:04:47'),
(26, 34, 1, 1.00, '2026-11-28 09:06:06', '2026-11-28 02:06:06', '2026-11-28 02:06:06'),
(27, 35, 1, 1.00, '2026-11-28 09:07:15', '2026-11-28 02:07:15', '2026-11-28 02:07:15'),
(28, 36, 1, 1.00, '2026-11-28 09:10:23', '2026-11-28 02:10:23', '2026-11-28 02:10:23'),
(29, 37, 4, 1.00, '2026-11-28 09:31:15', '2026-11-28 02:31:15', '2026-11-28 02:31:15');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `quyen`
--

CREATE TABLE `quyen` (
  `Ma_quyen` bigint(20) UNSIGNED NOT NULL,
  `Ten_quyen` varchar(100) NOT NULL,
  `Mo_ta` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `quyen`
--

INSERT INTO `quyen` (`Ma_quyen`, `Ten_quyen`, `Mo_ta`, `created_at`, `updated_at`) VALUES
(1, 'manage_users_roles', 'Quản lý người dùng và phân quyền hệ thống', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 'view_admin_reports', 'Xem báo cáo doanh thu, hao hụt, khách quay lại', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 'manage_farm_season', 'Quản lý mùa vụ và lô canh tác', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 'manage_farming_log', 'Cập nhật nhật ký canh tác, ảnh/video, kiểm định', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(5, 'manage_batch_qr', 'Tạo lô hàng, mã QR truy xuất và chứng nhận', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(6, 'manage_inventory_loss', 'Ghi nhận hao hụt, xuất hủy tồn kho theo lô', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(7, 'confirm_dispatch_order', 'Xác nhận đơn hàng và điều phối giao nhận', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(8, 'manage_flash_sale', 'Cấu hình chương trình Flash Sale cho lô cận hạn', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(9, 'handle_complaints', 'Tiếp nhận khiếu nại, duyệt hoàn tiền hoặc tạo đơn giao bù', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(10, 'place_order_subscription', 'Đặt mua lẻ, đăng ký gói định kỳ, dùng điểm, khiếu nại', '2026-11-17 13:54:30', '2026-11-17 13:54:30');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `san_pham`
--

CREATE TABLE `san_pham` (
  `Ma_san_pham` bigint(20) UNSIGNED NOT NULL,
  `Ma_danh_muc` bigint(20) UNSIGNED NOT NULL,
  `Ma_nong_trai` bigint(20) UNSIGNED NOT NULL DEFAULT 1,
  `Ten_san_pham` varchar(200) NOT NULL,
  `Mo_ta` text DEFAULT NULL,
  `Don_vi_tinh` varchar(50) NOT NULL,
  `Gia_ban` decimal(12,2) NOT NULL,
  `Hinh_anh_dai_dien` varchar(500) DEFAULT NULL,
  `Ty_le_tich_diem` decimal(5,2) NOT NULL DEFAULT 1.00,
  `Trang_thai` enum('Dang_ban','Tam_ngung') NOT NULL DEFAULT 'Dang_ban',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `san_pham`
--

INSERT INTO `san_pham` (`Ma_san_pham`, `Ma_danh_muc`, `Ma_nong_trai`, `Ten_san_pham`, `Mo_ta`, `Don_vi_tinh`, `Gia_ban`, `Hinh_anh_dai_dien`, `Ty_le_tich_diem`, `Trang_thai`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 'Xà lách Romaine hữu cơ', 'Xà lách lá giòn ngọt, trồng nhà màng không thuốc trừ sâu', 'kg', 35000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/4810c51d-5528-4954-b92f-907ecbeebdfe.jpg', 2.00, 'Dang_ban', '2026-11-17 13:54:30', '2026-11-28 00:51:44'),
(2, 2, 1, 'Cà chua Beef hữu cơ', 'Cà chua quả to, thịt dày, ít hạt, giàu Lycopene', 'kg', 45000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/cdbf3d1d-6943-4d85-8e8f-f04e99afdcdb.jpg', 1.50, 'Dang_ban', '2026-11-17 13:54:30', '2026-11-28 00:50:47'),
(3, 1, 1, 'Cải bó xôi Baby', 'Cải bó xôi non mềm, giàu sắt và vitamin', 'kg', 40000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/1808fd12-b9f9-4f61-af34-78a54dad6f5c.jpg', 2.00, 'Dang_ban', '2026-11-17 13:54:30', '2026-11-28 00:50:07'),
(4, 3, 1, 'Dưa lưới Taki nhà màng', 'Dưa lưới ruột cam giòn ngọt, trồng giá thể hữu cơ tại nhà màng', 'quả ~1.5kg', 120000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/2d53e599-ed70-4d46-b058-ec63349d9627.jpg', 3.00, 'Dang_ban', '2026-11-17 13:54:30', '2026-11-28 00:49:35'),
(5, 2, 1, 'Cà rốt Baby hữu cơ', 'Cà rốt củ nhỏ ngọt tự nhiên, không hóa chất', 'kg', 38000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/559887d9-b82f-4847-934f-0a16e95daddf.webp', 1.00, 'Dang_ban', '2026-11-17 13:54:30', '2026-11-23 13:01:08'),
(6, 4, 1, 'Húng quế hữu cơ', 'Rau thơm tinh dầu đậm, hái sáng sớm', 'bó 200g', 15000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/9e130096-0c2a-429b-aa6f-90c3f33bb764.jpg', 1.00, 'Dang_ban', '2026-11-17 13:54:30', '2026-11-28 00:49:01'),
(7, 1, 1, 'Cải Kale hữu cơ', 'Cải xoăn Kale trồng nhà màng, giàu chất xơ và chất chống oxy hóa', 'kg', 65000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/03695ccf-d39e-42bf-9803-90e72875ab2e.jpg', 2.00, 'Dang_ban', '2026-11-18 13:00:07', '2026-11-28 00:48:27'),
(8, 1, 1, 'Rau muống nước hữu cơ', 'Rau muống cọng giòn xanh non, canh tác sạch không hóa chất', 'bó 500g', 22000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/7c7f9e97-e823-4a43-9906-7b02182b8e17.jpg', 1.00, 'Dang_ban', '2026-11-18 13:00:07', '2026-11-28 00:47:46'),
(9, 1, 1, 'Cải ngọt hữu cơ', 'Cải ngọt lá xanh mướt, vị thanh mát tự nhiên', 'kg', 28000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/401f83f3-483b-4cf9-8bb7-8465fffe722a.jpg', 1.00, 'Dang_ban', '2026-11-18 13:00:07', '2026-11-28 00:47:04'),
(10, 2, 1, 'Dưa leo Baby nhà màng', 'Dưa leo trái nhỏ giòn ngọt, ít hạt, ăn sống trực tiếp', 'kg', 42000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/0a323901-2545-48db-abe6-a4cf0d02e0bf.jpg', 1.50, 'Dang_ban', '2026-11-18 13:00:07', '2026-11-28 00:44:23'),
(11, 2, 1, 'Bí đỏ Nhật hữu cơ', 'Bí đỏ thịt dẻo bùi ngọt đậm, giàu beta-carotene', 'kg', 52000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/b5acc76f-85c0-4c44-9fd9-2ef9eaeb1465.jpg', 1.50, 'Dang_ban', '2026-11-18 13:00:07', '2026-11-28 00:43:13'),
(12, 2, 1, 'Khoai lang mật Đà Lạt', 'Khoai lang ruột vàng dẻo thơm, nướng lên tươm mật tự nhiên', 'kg', 48000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/502e9bb4-84ae-4f5c-a8ad-14664240e569.jpg', 1.50, 'Dang_ban', '2026-11-18 13:00:07', '2026-11-28 00:40:54'),
(13, 3, 1, 'Dâu tây giống Nhật nhà màng', 'Dâu tây trồng giá thể công nghệ cao, trái đỏ mọng thơm ngọt', 'hộp 500g', 145000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/686afb5e-e6da-4aee-8b66-6b5246b245ce.webp', 3.00, 'Dang_ban', '2026-11-18 13:00:07', '2026-11-22 07:18:24'),
(14, 3, 1, 'Cà chua bi mật nhà màng', 'Cà chua bi, hay còn gọi là cà chua cherry, là một loại rau ăn quả phổ biến và có giá trị dinh dưỡng cao. Trong những năm gần đây, mô hình trồng cà chua bi trong nhà màng đã trở thành xu hướng được nhiều nông dân áp dụng nhờ vào khả năng kiểm soát môi trường, giảm sâu bệnh và tăng năng suất. Cà chua bi được trồng trên giá thể như mụn dừa, tro trấu và phân trùn quế, với hệ thống tưới nhỏ giọt cung cấp nước và phân bón đồng thời. Mô hình này không chỉ cải thiện năng suất cây trồng gấp 1,5 – 2 lần so với truyền thống mà còn đảm bảo sản phẩm an toàn, góp phần phát triển nền nông nghiệp bền vững và hiệu quả kinh tế cao.', 'hộp 500g', 58000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/b040169b-0bfd-4792-9b4e-9f9e5e1db9d4.webp', 2.00, 'Dang_ban', '2026-11-18 13:00:07', '2026-11-23 07:32:17'),
(15, 4, 1, 'Hành lá hữu cơ', 'Hành lá thơm nồng, trồng đất sạch xử lý vi sinh', 'bó 200g', 16000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/ddf149be-77bc-4fc9-8c6d-912aefcd06d6.webp', 1.00, 'Dang_ban', '2026-11-18 13:00:07', '2026-11-28 00:42:33'),
(16, 4, 1, 'Bạc hà hữu cơ', 'Lá bạc hà tươi mát giàu tinh dầu, thích hợp pha trà và nấu ăn', 'bó 150g', 18000.00, 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/products/2026/11/e2640e6d-3bd2-44e4-9815-66825acd2c36.webp', 1.00, 'Dang_ban', '2026-11-18 13:00:07', '2026-11-28 00:41:47');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('U79dkVBpxq3lVYfBCIB4HXpVe7mxVZg1xKdo6N4z', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT; Windows NT 10.0; en-US) WindowsPowerShell/5.1.26100.9818', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiZGNLMXhOdTFrQzR4ZGk2WDl1UkZkZEswaEJ1Z3FobTVZSGxxZjNVYiI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjE6Imh0dHA6Ly8xMjcuMC4wLjE6ODAwMCI7czo1OiJyb3V0ZSI7Tjt9czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319fQ==', 1795574445);

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `tep_bang_chung`
--

CREATE TABLE `tep_bang_chung` (
  `Ma_tep` bigint(20) UNSIGNED NOT NULL,
  `Ma_khieu_nai` bigint(20) UNSIGNED NOT NULL,
  `Loai_tep` enum('Hinh_anh','Video') NOT NULL,
  `Duong_dan` varchar(500) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `tep_bang_chung`
--

INSERT INTO `tep_bang_chung` (`Ma_tep`, `Ma_khieu_nai`, `Loai_tep`, `Duong_dan`, `created_at`, `updated_at`) VALUES
(1, 1, 'Hinh_anh', '/uploads/complaints/kn1_ca_chua_dap_01.jpg', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 1, 'Video', '/uploads/complaints/kn1_mo_hop_video.mp4', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 2, 'Hinh_anh', '/uploads/complaints/kn2_kiem_hang.jpg', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 3, 'Hinh_anh', 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/complaints/2026/11/e59d6483-59b4-4a28-bd67-ca851666258e.webp', '2026-11-22 06:14:53', '2026-11-22 06:14:53'),
(5, 3, 'Hinh_anh', 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/complaints/2026/11/846da40c-cd29-43c8-9ace-645d4b851214.webp', '2026-11-22 06:14:53', '2026-11-22 06:14:53'),
(6, 4, 'Video', 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/complaints/2026/11/10b9b26d-f623-421d-b8c1-55c550baec2e.mp4', '2026-11-28 02:09:30', '2026-11-28 02:09:30'),
(7, 4, 'Hinh_anh', 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/complaints/2026/11/a52de2df-6b17-4c0b-b75a-1fbddbab399a.webp', '2026-11-28 02:09:31', '2026-11-28 02:09:31');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `tep_nhat_ky`
--

CREATE TABLE `tep_nhat_ky` (
  `Ma_tep` bigint(20) UNSIGNED NOT NULL,
  `Ma_nhat_ky` bigint(20) UNSIGNED NOT NULL,
  `Loai_tep` enum('Hinh_anh','Video') NOT NULL,
  `Duong_dan` varchar(500) NOT NULL,
  `Mo_ta` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `tep_nhat_ky`
--

INSERT INTO `tep_nhat_ky` (`Ma_tep`, `Ma_nhat_ky`, `Loai_tep`, `Duong_dan`, `Mo_ta`, `created_at`, `updated_at`) VALUES
(1, 1, 'Hinh_anh', '/uploads/logs/lo_a01_gieo_hat.jpg', 'Khay ươm hạt giống ngày đầu tiên', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 2, 'Hinh_anh', '/uploads/logs/lo_a01_bon_phan.jpg', 'Bón phân hữu cơ trùn quế', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 3, 'Video', '/uploads/logs/lo_a01_tuoi_tieu.mp4', 'Video hệ thống tưới phun sương tự động', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 4, 'Hinh_anh', '/uploads/logs/lo_a01_thu_hoach.jpg', 'Rau thu hoạch sáng sớm trước khi đóng gói', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(5, 6, 'Hinh_anh', '/uploads/logs/lo_a02_ca_chua.jpg', 'Cà chua Beef thu hoạch tại vườn', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(6, 7, 'Hinh_anh', 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/farming_logs/farm_log_7_KJliHhTt33.png', 'Screenshot 2026-05-23 141547.png', '2026-11-18 08:41:20', '2026-11-18 08:41:20'),
(7, 8, 'Hinh_anh', 'https://pub-48bd396b58a44984919181b1a0062072.r2.dev/farming-logs/2026/11/8780f541-cb47-45af-a42a-1dbc5beb1606.webp', 'Screenshot 2026-05-23 141623.png', '2026-11-18 08:50:13', '2026-11-18 08:50:13');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `thanh_toan`
--

CREATE TABLE `thanh_toan` (
  `Ma_thanh_toan` bigint(20) UNSIGNED NOT NULL,
  `Ma_don_hang` bigint(20) UNSIGNED DEFAULT NULL,
  `Ma_dang_ky_goi` bigint(20) UNSIGNED DEFAULT NULL,
  `Phuong_thuc` enum('ApiPay','Mien_phi_goi','Giao_bu','COD') NOT NULL DEFAULT 'ApiPay',
  `So_tien` decimal(12,2) NOT NULL,
  `Trang_thai` enum('Khoi_tao','Thanh_cong','That_bai','Da_hoan_tien') NOT NULL DEFAULT 'Khoi_tao',
  `Thoi_gian_thanh_toan` datetime DEFAULT NULL,
  `Ma_giao_dich_apipay` varchar(100) DEFAULT NULL,
  `Ma_yeu_cau_apipay` varchar(100) DEFAULT NULL,
  `Noi_dung_thanh_toan` varchar(100) DEFAULT NULL,
  `Ma_tham_chieu_ngan_hang` varchar(100) DEFAULT NULL,
  `Duong_dan_thanh_toan` varchar(500) DEFAULT NULL,
  `Ma_giao_dich_tham_chieu_cu` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Đang đổ dữ liệu cho bảng `thanh_toan`
--

INSERT INTO `thanh_toan` (`Ma_thanh_toan`, `Ma_don_hang`, `Ma_dang_ky_goi`, `Phuong_thuc`, `So_tien`, `Trang_thai`, `Thoi_gian_thanh_toan`, `Ma_giao_dich_apipay`, `Ma_yeu_cau_apipay`, `Noi_dung_thanh_toan`, `Ma_tham_chieu_ngan_hang`, `Duong_dan_thanh_toan`, `Ma_giao_dich_tham_chieu_cu`, `created_at`, `updated_at`) VALUES
(1, NULL, 1, 'ApiPay', 950000.00, 'Thanh_cong', '2026-11-01 08:10:00', 'APIPAY_SUB_20261101_001', NULL, NULL, NULL, NULL, NULL, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 1, NULL, 'ApiPay', 160000.00, 'Thanh_cong', '2026-11-12 09:16:30', 'APIPAY_ORD_20261112_001', NULL, NULL, NULL, NULL, NULL, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 2, NULL, 'ApiPay', 191000.00, 'Thanh_cong', '2026-11-12 14:21:15', 'APIPAY_ORD_20261112_002', NULL, NULL, NULL, NULL, NULL, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 3, 1, 'Mien_phi_goi', 0.00, 'Thanh_cong', '2026-11-13 06:00:00', NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(5, 4, NULL, 'Giao_bu', 0.00, 'Thanh_cong', '2026-11-13 09:00:00', NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(6, 6, NULL, 'ApiPay', 124680.00, 'That_bai', NULL, NULL, 'test_pr_332e91c30cb85d92', 'DH6XYSNJPUME', NULL, 'https://pay.apipay.vn/test_pr_332e91c30cb85d92', NULL, '2026-11-20 14:45:06', '2026-11-20 14:45:32'),
(7, 7, NULL, 'ApiPay', 124680.00, 'That_bai', NULL, NULL, 'test_pr_554c3072d3a45cab', 'DH7XMSDMFETA', NULL, 'https://pay.apipay.vn/test_pr_554c3072d3a45cab', NULL, '2026-11-20 14:53:20', '2026-11-20 14:56:14'),
(8, 8, NULL, 'ApiPay', 124680.00, 'That_bai', NULL, NULL, 'test_pr_f5559fcbcb665967', 'DH8XSOKEZ1OP', NULL, 'https://pay.apipay.vn/test_pr_f5559fcbcb665967', NULL, '2026-11-21 00:38:03', '2026-11-21 00:40:25'),
(9, 9, NULL, 'ApiPay', 75460.00, 'Khoi_tao', NULL, NULL, 'APIPAYJSC70KZF8BFW3', 'DH9XDR9GKHWR', NULL, 'https://pay.apipay.vn/APIPAYJSC70KZF8BFW3', NULL, '2026-11-21 03:25:11', '2026-11-21 03:25:12'),
(10, 11, NULL, 'ApiPay', 76820.00, 'That_bai', NULL, NULL, 'APIPAYJSCWAFGK5R9PF', 'DH11X4YSLNBPP', NULL, 'https://pay.apipay.vn/APIPAYJSCWAFGK5R9PF', NULL, '2026-11-21 09:34:43', '2026-11-21 09:35:08'),
(11, 12, NULL, 'ApiPay', 61800.00, 'That_bai', NULL, NULL, 'APIPAYJSCPDR9ZMKUSZ', 'DH12XFAISKGHY', NULL, 'https://pay.apipay.vn/APIPAYJSCPDR9ZMKUSZ', NULL, '2026-11-21 09:36:30', '2026-11-21 09:37:06'),
(12, 13, NULL, 'ApiPay', 119800.00, 'That_bai', NULL, NULL, 'APIPAYJSC8HXUZMQRNV', 'DH13X6EQJUSX4', NULL, 'https://pay.apipay.vn/APIPAYJSC8HXUZMQRNV', NULL, '2026-11-21 14:54:45', '2026-11-21 14:55:06'),
(13, NULL, 2, 'ApiPay', 950000.00, 'That_bai', NULL, NULL, 'APIPAYJSCA50T97FD49', 'DK2XDIZFGYF1', NULL, 'https://pay.apipay.vn/APIPAYJSCA50T97FD49', NULL, '2026-11-21 15:46:22', '2026-11-22 04:37:14'),
(14, 18, NULL, 'ApiPay', 51050.00, 'That_bai', NULL, NULL, 'APIPAYJSCU240NZN8W7', 'DH18XNIDSXORG', NULL, 'https://pay.apipay.vn/APIPAYJSCU240NZN8W7', NULL, '2026-11-25 01:41:47', '2026-11-28 00:39:00'),
(15, 19, NULL, 'ApiPay', 71050.00, 'That_bai', NULL, NULL, 'APIPAYJSCRQSUB5H9DU', 'DH19XWLNWX6FU', NULL, 'https://pay.apipay.vn/APIPAYJSCRQSUB5H9DU', NULL, '2026-11-25 01:54:41', '2026-11-28 00:39:00'),
(16, 20, NULL, 'ApiPay', 2130.00, 'That_bai', NULL, NULL, NULL, 'DH20X27JSSC9J', NULL, NULL, NULL, '2026-11-25 02:43:35', '2026-11-28 00:39:00'),
(17, 21, NULL, 'ApiPay', 2130.00, 'That_bai', NULL, NULL, 'APIPAYJSC17YQS3RYQ5', 'DH21XJUV4OUFU', NULL, 'https://pay.apipay.vn/APIPAYJSC17YQS3RYQ5', NULL, '2026-11-25 02:46:39', '2026-11-28 00:39:00'),
(18, 22, NULL, 'ApiPay', 2130.00, 'That_bai', NULL, NULL, 'APIPAYJSCE2CD7Q750F', 'DH22X2IK21WQL', NULL, 'https://pay.apipay.vn/APIPAYJSCE2CD7Q750F', NULL, '2026-11-25 02:50:50', '2026-11-28 00:39:00'),
(19, 23, NULL, 'ApiPay', 51800.00, 'That_bai', NULL, NULL, 'APIPAYJSCPTUXFV00TC', 'DH23XDSLHGYLK', NULL, 'https://pay.apipay.vn/APIPAYJSCPTUXFV00TC', NULL, '2026-11-25 03:04:18', '2026-11-28 00:39:00'),
(20, 24, NULL, 'ApiPay', 61860.00, 'Thanh_cong', '2026-11-27 13:59:02', NULL, 'APIPAYJSCCN9AC8CWXV', 'DH24X9FRUS7LV', NULL, 'https://pay.apipay.vn/APIPAYJSCCN9AC8CWXV', NULL, '2026-11-27 06:58:34', '2026-11-27 06:59:02'),
(21, 27, NULL, 'ApiPay', 56230.00, 'That_bai', NULL, NULL, 'APIPAYJSCH56DNTEGRL', 'DH27XIDZAQ0LV', NULL, 'https://pay.apipay.vn/APIPAYJSCH56DNTEGRL', NULL, '2026-11-28 02:04:47', '2026-11-28 02:05:11'),
(22, 28, NULL, 'COD', 53230.00, 'That_bai', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-28 02:06:06', '2026-11-28 02:06:21'),
(23, 29, NULL, 'COD', 53230.00, 'Thanh_cong', '2026-11-28 09:07:49', NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-28 02:07:15', '2026-11-28 02:07:49'),
(24, 30, NULL, 'Giao_bu', 0.00, 'Thanh_cong', '2026-11-28 09:10:23', NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-28 02:10:23', '2026-11-28 02:10:23'),
(25, 31, NULL, 'ApiPay', 56230.00, 'Thanh_cong', '2026-11-28 09:31:31', NULL, 'APIPAYJSCBTDAZQ0ZHC', 'DH31X3KB6505Q', NULL, 'https://pay.apipay.vn/APIPAYJSCBTDAZQ0ZHC', NULL, '2026-11-28 02:31:16', '2026-11-28 02:31:31');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `vai_tro`
--

CREATE TABLE `vai_tro` (
  `Ma_vai_tro` bigint(20) UNSIGNED NOT NULL,
  `Ten_vai_tro` varchar(50) NOT NULL,
  `Mo_ta` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `vai_tro`
--

INSERT INTO `vai_tro` (`Ma_vai_tro`, `Ten_vai_tro`, `Mo_ta`, `created_at`, `updated_at`) VALUES
(1, 'Admin', 'Quản trị viên toàn hệ thống', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(2, 'Sales', 'Nhân viên Bán hàng và Chăm sóc khách hàng', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(3, 'Farm_Staff', 'Nhân viên Nông trại (cô lập quyền doanh thu & dữ liệu khách)', '2026-11-17 13:54:30', '2026-11-17 13:54:30'),
(4, 'Customer', 'Khách hàng thành viên', '2026-11-17 13:54:30', '2026-11-17 13:54:30');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `vai_tro_quyen`
--

CREATE TABLE `vai_tro_quyen` (
  `Ma_vai_tro` bigint(20) UNSIGNED NOT NULL,
  `Ma_quyen` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `vai_tro_quyen`
--

INSERT INTO `vai_tro_quyen` (`Ma_vai_tro`, `Ma_quyen`) VALUES
(1, 1),
(1, 2),
(1, 3),
(1, 4),
(1, 5),
(1, 6),
(1, 7),
(1, 8),
(1, 9),
(1, 10),
(2, 7),
(2, 8),
(2, 9),
(3, 3),
(3, 4),
(3, 5),
(3, 6),
(4, 10);

--
-- Chỉ mục cho các bảng đã đổ
--

--
-- Chỉ mục cho bảng `bien_dong_kho`
--
ALTER TABLE `bien_dong_kho`
  ADD PRIMARY KEY (`Ma_bien_dong`),
  ADD KEY `idx_bdk_loai_ngay` (`Loai_bien_dong`,`Ngay_ghi_nhan`),
  ADD KEY `fk_bdk_lo_hang` (`Ma_lo_hang`),
  ADD KEY `fk_bdk_nhan_vien` (`Ma_nhan_vien`);

--
-- Chỉ mục cho bảng `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

--
-- Chỉ mục cho bảng `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

--
-- Chỉ mục cho bảng `cau_hinh_he_thong`
--
ALTER TABLE `cau_hinh_he_thong`
  ADD PRIMARY KEY (`Khoa`);

--
-- Chỉ mục cho bảng `chi_tiet_don_hang`
--
ALTER TABLE `chi_tiet_don_hang`
  ADD PRIMARY KEY (`Ma_ct_don_hang`),
  ADD KEY `fk_ctdh_don_hang` (`Ma_don_hang`),
  ADD KEY `fk_ctdh_san_pham` (`Ma_san_pham`),
  ADD KEY `fk_ctdh_flash_sale` (`Ma_ct_flash_sale`);

--
-- Chỉ mục cho bảng `chi_tiet_flash_sale`
--
ALTER TABLE `chi_tiet_flash_sale`
  ADD PRIMARY KEY (`Ma_ct_flash_sale`),
  ADD KEY `fk_ctfs_flash_sale` (`Ma_flash_sale`),
  ADD KEY `fk_ctfs_lo_hang` (`Ma_lo_hang`);

--
-- Chỉ mục cho bảng `chi_tiet_gio_hang`
--
ALTER TABLE `chi_tiet_gio_hang`
  ADD PRIMARY KEY (`Ma_ct_gio_hang`),
  ADD UNIQUE KEY `uq_gio_hang_san_pham` (`Ma_gio_hang`,`Ma_san_pham`),
  ADD KEY `fk_ctgh_san_pham` (`Ma_san_pham`);

--
-- Chỉ mục cho bảng `chi_tiet_goi`
--
ALTER TABLE `chi_tiet_goi`
  ADD PRIMARY KEY (`Ma_ct_goi`),
  ADD KEY `fk_ctg_goi` (`Ma_goi`),
  ADD KEY `fk_ctg_san_pham` (`Ma_san_pham`);

--
-- Chỉ mục cho bảng `chung_nhan`
--
ALTER TABLE `chung_nhan`
  ADD PRIMARY KEY (`Ma_chung_nhan`),
  ADD KEY `fk_cn_lo_hang` (`Ma_lo_hang`),
  ADD KEY `fk_cn_san_pham` (`Ma_san_pham`);

--
-- Chỉ mục cho bảng `chuong_trinh_flash_sale`
--
ALTER TABLE `chuong_trinh_flash_sale`
  ADD PRIMARY KEY (`Ma_flash_sale`),
  ADD KEY `idx_fs_active_window` (`Trang_thai`,`Thoi_gian_bat_dau`,`Thoi_gian_ket_thuc`),
  ADD KEY `fk_fs_sales` (`Ma_sales_tao`);

--
-- Chỉ mục cho bảng `dang_ky_goi`
--
ALTER TABLE `dang_ky_goi`
  ADD PRIMARY KEY (`Ma_dang_ky`),
  ADD UNIQUE KEY `uq_dang_ky_idempotency` (`Yeu_cau_idempotency`),
  ADD KEY `idx_dkg_trang_thai_ngay` (`Trang_thai`,`Ngay_bat_dau`,`Ngay_ket_thuc`),
  ADD KEY `fk_dkg_nguoi_dung` (`Ma_nguoi_dung`),
  ADD KEY `fk_dkg_goi` (`Ma_goi`),
  ADD KEY `fk_dkg_dia_chi` (`Ma_dia_chi`);

--
-- Chỉ mục cho bảng `danh_muc`
--
ALTER TABLE `danh_muc`
  ADD PRIMARY KEY (`Ma_danh_muc`);

--
-- Chỉ mục cho bảng `dia_chi_giao_hang`
--
ALTER TABLE `dia_chi_giao_hang`
  ADD PRIMARY KEY (`Ma_dia_chi`),
  ADD KEY `idx_dc_user_mac_dinh` (`Ma_nguoi_dung`,`La_mac_dinh`);

--
-- Chỉ mục cho bảng `diem_tich_luy`
--
ALTER TABLE `diem_tich_luy`
  ADD PRIMARY KEY (`Ma_gd_diem`),
  ADD KEY `idx_dtl_nguoi_dung` (`Ma_nguoi_dung`),
  ADD KEY `fk_dtl_don_hang` (`Ma_don_hang`);

--
-- Chỉ mục cho bảng `don_hang`
--
ALTER TABLE `don_hang`
  ADD PRIMARY KEY (`Ma_don_hang`),
  ADD KEY `idx_dh_trang_thai_ngay_dat` (`Trang_thai`,`Ngay_dat`),
  ADD KEY `idx_dh_user_trang_thai` (`Ma_nguoi_dung`,`Trang_thai`,`Ngay_dat`),
  ADD KEY `fk_dh_dia_chi` (`Ma_dia_chi`),
  ADD KEY `fk_dh_nhan_vien` (`Ma_nhan_vien_xac_nhan`),
  ADD KEY `fk_dh_dang_ky_goi` (`Ma_dang_ky_goi`),
  ADD KEY `fk_dh_don_goc` (`Ma_don_goc`),
  ADD KEY `fk_dh_khieu_nai` (`Ma_khieu_nai`),
  ADD KEY `idx_dh_sales_status_date` (`Trang_thai`,`Ngay_dat`);

--
-- Chỉ mục cho bảng `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Chỉ mục cho bảng `giao_hang`
--
ALTER TABLE `giao_hang`
  ADD PRIMARY KEY (`Ma_giao_hang`),
  ADD UNIQUE KEY `giao_hang_ma_don_hang_unique` (`Ma_don_hang`),
  ADD KEY `fk_ghang_nhan_vien` (`Ma_nhan_vien_dieu_phoi`);

--
-- Chỉ mục cho bảng `gio_hang`
--
ALTER TABLE `gio_hang`
  ADD PRIMARY KEY (`Ma_gio_hang`),
  ADD UNIQUE KEY `gio_hang_ma_nguoi_dung_unique` (`Ma_nguoi_dung`);

--
-- Chỉ mục cho bảng `goi_dinh_ky`
--
ALTER TABLE `goi_dinh_ky`
  ADD PRIMARY KEY (`Ma_goi`);

--
-- Chỉ mục cho bảng `hinh_anh_nong_trai`
--
ALTER TABLE `hinh_anh_nong_trai`
  ADD PRIMARY KEY (`Ma_hinh_anh`),
  ADD KEY `idx_hant_nt_thu_tu` (`Ma_nong_trai`,`Thu_tu`);

--
-- Chỉ mục cho bảng `hinh_anh_san_pham`
--
ALTER TABLE `hinh_anh_san_pham`
  ADD PRIMARY KEY (`Ma_hinh_anh`),
  ADD KEY `idx_hasp_sp_thu_tu` (`Ma_san_pham`,`Thu_tu`);

--
-- Chỉ mục cho bảng `hoan_tien`
--
ALTER TABLE `hoan_tien`
  ADD PRIMARY KEY (`Ma_hoan_tien`),
  ADD UNIQUE KEY `hoan_tien_ma_khieu_nai_unique` (`Ma_khieu_nai`),
  ADD KEY `fk_ht_thanh_toan` (`Ma_thanh_toan`);

--
-- Chỉ mục cho bảng `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Chỉ mục cho bảng `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Chỉ mục cho bảng `ket_qua_kiem_dinh`
--
ALTER TABLE `ket_qua_kiem_dinh`
  ADD PRIMARY KEY (`Ma_kiem_dinh`),
  ADD KEY `idx_kqkd_nt_loai_ngay` (`Ma_nong_trai`,`Loai_mau`,`Ngay_kiem_dinh`);

--
-- Chỉ mục cho bảng `khieu_nai`
--
ALTER TABLE `khieu_nai`
  ADD PRIMARY KEY (`Ma_khieu_nai`),
  ADD KEY `idx_kn_trang_thai_ngay` (`Trang_thai`,`created_at`),
  ADD KEY `fk_kn_don_hang` (`Ma_don_hang`),
  ADD KEY `fk_kn_nguoi_dung` (`Ma_nguoi_dung`),
  ADD KEY `fk_kn_nhan_vien` (`Ma_nhan_vien_xu_ly`);

--
-- Chỉ mục cho bảng `lich_giao_dinh_ky`
--
ALTER TABLE `lich_giao_dinh_ky`
  ADD PRIMARY KEY (`Ma_lich_giao`),
  ADD UNIQUE KEY `uq_dang_ky_thu` (`Ma_dang_ky`,`Thu_trong_tuan`),
  ADD KEY `idx_lgdk_trang_thai_thu` (`Trang_thai`,`Thu_trong_tuan`);

--
-- Chỉ mục cho bảng `lo_canh_tac`
--
ALTER TABLE `lo_canh_tac`
  ADD PRIMARY KEY (`Ma_lo_canh_tac`),
  ADD KEY `idx_lct_sp_trang_thai` (`Ma_san_pham`,`Trang_thai`),
  ADD KEY `fk_lct_mua_vu` (`Ma_mua_vu`);

--
-- Chỉ mục cho bảng `lo_hang`
--
ALTER TABLE `lo_hang`
  ADD PRIMARY KEY (`Ma_lo_hang`),
  ADD KEY `idx_lo_hang_fefo` (`Trang_thai`,`Han_su_dung`,`So_luong_con_lai`),
  ADD KEY `idx_lh_lct_fefo` (`Ma_lo_canh_tac`,`Trang_thai`,`Han_su_dung`),
  ADD KEY `fk_lh_nhan_vien` (`Ma_nhan_vien_phu_trach`);

--
-- Chỉ mục cho bảng `ma_qr_truy_xuat`
--
ALTER TABLE `ma_qr_truy_xuat`
  ADD PRIMARY KEY (`Ma_qr`),
  ADD UNIQUE KEY `ma_qr_truy_xuat_ma_lo_hang_unique` (`Ma_lo_hang`),
  ADD UNIQUE KEY `ma_qr_truy_xuat_chuoi_ma_qr_unique` (`Chuoi_ma_qr`),
  ADD KEY `fk_qr_nhan_vien` (`Ma_nhan_vien_tao`);

--
-- Chỉ mục cho bảng `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Chỉ mục cho bảng `mua_vu`
--
ALTER TABLE `mua_vu`
  ADD PRIMARY KEY (`Ma_mua_vu`),
  ADD KEY `fk_mv_nong_trai` (`Ma_nong_trai`);

--
-- Chỉ mục cho bảng `nguoi_dung`
--
ALTER TABLE `nguoi_dung`
  ADD PRIMARY KEY (`Ma_nguoi_dung`),
  ADD UNIQUE KEY `nguoi_dung_email_unique` (`Email`),
  ADD UNIQUE KEY `nguoi_dung_so_dien_thoai_unique` (`So_dien_thoai`),
  ADD KEY `idx_nd_trang_thai_vai_tro` (`Trang_thai`,`Ma_vai_tro`),
  ADD KEY `fk_nd_vai_tro` (`Ma_vai_tro`);

--
-- Chỉ mục cho bảng `nhat_ky_canh_tac`
--
ALTER TABLE `nhat_ky_canh_tac`
  ADD PRIMARY KEY (`Ma_nhat_ky`),
  ADD KEY `idx_nk_lo_thoi_gian` (`Ma_lo_canh_tac`,`Thoi_gian_thuc_hien`),
  ADD KEY `fk_nk_nhan_vien` (`Ma_nhan_vien`);

--
-- Chỉ mục cho bảng `nong_trai`
--
ALTER TABLE `nong_trai`
  ADD PRIMARY KEY (`Ma_nong_trai`);

--
-- Chỉ mục cho bảng `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Chỉ mục cho bảng `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  ADD KEY `personal_access_tokens_expires_at_index` (`expires_at`);

--
-- Chỉ mục cho bảng `phan_bo_lo_hang`
--
ALTER TABLE `phan_bo_lo_hang`
  ADD PRIMARY KEY (`Ma_phan_bo`),
  ADD KEY `fk_pblh_ct_don_hang` (`Ma_ct_don_hang`),
  ADD KEY `fk_pblh_lo_hang` (`Ma_lo_hang`);

--
-- Chỉ mục cho bảng `quyen`
--
ALTER TABLE `quyen`
  ADD PRIMARY KEY (`Ma_quyen`),
  ADD UNIQUE KEY `quyen_ten_quyen_unique` (`Ten_quyen`);

--
-- Chỉ mục cho bảng `san_pham`
--
ALTER TABLE `san_pham`
  ADD PRIMARY KEY (`Ma_san_pham`),
  ADD KEY `idx_sp_danh_muc_gia` (`Ma_danh_muc`,`Trang_thai`,`Gia_ban`),
  ADD KEY `idx_sp_trang_thai_ten` (`Trang_thai`,`Ten_san_pham`),
  ADD KEY `fk_sp_nong_trai` (`Ma_nong_trai`);

--
-- Chỉ mục cho bảng `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Chỉ mục cho bảng `tep_bang_chung`
--
ALTER TABLE `tep_bang_chung`
  ADD PRIMARY KEY (`Ma_tep`),
  ADD KEY `fk_tbc_khieu_nai` (`Ma_khieu_nai`);

--
-- Chỉ mục cho bảng `tep_nhat_ky`
--
ALTER TABLE `tep_nhat_ky`
  ADD PRIMARY KEY (`Ma_tep`),
  ADD KEY `fk_tnk_nhat_ky` (`Ma_nhat_ky`);

--
-- Chỉ mục cho bảng `thanh_toan`
--
ALTER TABLE `thanh_toan`
  ADD PRIMARY KEY (`Ma_thanh_toan`),
  ADD UNIQUE KEY `thanh_toan_ma_giao_dich_apipay_unique` (`Ma_giao_dich_apipay`),
  ADD UNIQUE KEY `thanh_toan_ma_yeu_cau_apipay_unique` (`Ma_yeu_cau_apipay`),
  ADD UNIQUE KEY `thanh_toan_noi_dung_thanh_toan_unique` (`Noi_dung_thanh_toan`),
  ADD KEY `idx_tt_phuong_thuc_trang_thai` (`Phuong_thuc`,`Trang_thai`),
  ADD KEY `fk_tt_don_hang` (`Ma_don_hang`),
  ADD KEY `fk_tt_dang_ky_goi` (`Ma_dang_ky_goi`);

--
-- Chỉ mục cho bảng `vai_tro`
--
ALTER TABLE `vai_tro`
  ADD PRIMARY KEY (`Ma_vai_tro`),
  ADD UNIQUE KEY `vai_tro_ten_vai_tro_unique` (`Ten_vai_tro`);

--
-- Chỉ mục cho bảng `vai_tro_quyen`
--
ALTER TABLE `vai_tro_quyen`
  ADD PRIMARY KEY (`Ma_vai_tro`,`Ma_quyen`),
  ADD KEY `fk_vtq_quyen` (`Ma_quyen`);

--
-- AUTO_INCREMENT cho các bảng đã đổ
--

--
-- AUTO_INCREMENT cho bảng `bien_dong_kho`
--
ALTER TABLE `bien_dong_kho`
  MODIFY `Ma_bien_dong` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT cho bảng `chi_tiet_don_hang`
--
ALTER TABLE `chi_tiet_don_hang`
  MODIFY `Ma_ct_don_hang` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=38;

--
-- AUTO_INCREMENT cho bảng `chi_tiet_flash_sale`
--
ALTER TABLE `chi_tiet_flash_sale`
  MODIFY `Ma_ct_flash_sale` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT cho bảng `chi_tiet_gio_hang`
--
ALTER TABLE `chi_tiet_gio_hang`
  MODIFY `Ma_ct_gio_hang` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT cho bảng `chi_tiet_goi`
--
ALTER TABLE `chi_tiet_goi`
  MODIFY `Ma_ct_goi` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT cho bảng `chung_nhan`
--
ALTER TABLE `chung_nhan`
  MODIFY `Ma_chung_nhan` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT cho bảng `chuong_trinh_flash_sale`
--
ALTER TABLE `chuong_trinh_flash_sale`
  MODIFY `Ma_flash_sale` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT cho bảng `dang_ky_goi`
--
ALTER TABLE `dang_ky_goi`
  MODIFY `Ma_dang_ky` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT cho bảng `danh_muc`
--
ALTER TABLE `danh_muc`
  MODIFY `Ma_danh_muc` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT cho bảng `dia_chi_giao_hang`
--
ALTER TABLE `dia_chi_giao_hang`
  MODIFY `Ma_dia_chi` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT cho bảng `diem_tich_luy`
--
ALTER TABLE `diem_tich_luy`
  MODIFY `Ma_gd_diem` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT cho bảng `don_hang`
--
ALTER TABLE `don_hang`
  MODIFY `Ma_don_hang` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=32;

--
-- AUTO_INCREMENT cho bảng `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `giao_hang`
--
ALTER TABLE `giao_hang`
  MODIFY `Ma_giao_hang` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT cho bảng `gio_hang`
--
ALTER TABLE `gio_hang`
  MODIFY `Ma_gio_hang` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT cho bảng `goi_dinh_ky`
--
ALTER TABLE `goi_dinh_ky`
  MODIFY `Ma_goi` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT cho bảng `hinh_anh_nong_trai`
--
ALTER TABLE `hinh_anh_nong_trai`
  MODIFY `Ma_hinh_anh` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT cho bảng `hinh_anh_san_pham`
--
ALTER TABLE `hinh_anh_san_pham`
  MODIFY `Ma_hinh_anh` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT cho bảng `hoan_tien`
--
ALTER TABLE `hoan_tien`
  MODIFY `Ma_hoan_tien` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT cho bảng `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT cho bảng `ket_qua_kiem_dinh`
--
ALTER TABLE `ket_qua_kiem_dinh`
  MODIFY `Ma_kiem_dinh` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT cho bảng `khieu_nai`
--
ALTER TABLE `khieu_nai`
  MODIFY `Ma_khieu_nai` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT cho bảng `lich_giao_dinh_ky`
--
ALTER TABLE `lich_giao_dinh_ky`
  MODIFY `Ma_lich_giao` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT cho bảng `lo_canh_tac`
--
ALTER TABLE `lo_canh_tac`
  MODIFY `Ma_lo_canh_tac` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT cho bảng `lo_hang`
--
ALTER TABLE `lo_hang`
  MODIFY `Ma_lo_hang` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT cho bảng `ma_qr_truy_xuat`
--
ALTER TABLE `ma_qr_truy_xuat`
  MODIFY `Ma_qr` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT cho bảng `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT cho bảng `mua_vu`
--
ALTER TABLE `mua_vu`
  MODIFY `Ma_mua_vu` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT cho bảng `nguoi_dung`
--
ALTER TABLE `nguoi_dung`
  MODIFY `Ma_nguoi_dung` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT cho bảng `nhat_ky_canh_tac`
--
ALTER TABLE `nhat_ky_canh_tac`
  MODIFY `Ma_nhat_ky` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT cho bảng `nong_trai`
--
ALTER TABLE `nong_trai`
  MODIFY `Ma_nong_trai` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT cho bảng `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=77;

--
-- AUTO_INCREMENT cho bảng `phan_bo_lo_hang`
--
ALTER TABLE `phan_bo_lo_hang`
  MODIFY `Ma_phan_bo` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=30;

--
-- AUTO_INCREMENT cho bảng `quyen`
--
ALTER TABLE `quyen`
  MODIFY `Ma_quyen` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT cho bảng `san_pham`
--
ALTER TABLE `san_pham`
  MODIFY `Ma_san_pham` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT cho bảng `tep_bang_chung`
--
ALTER TABLE `tep_bang_chung`
  MODIFY `Ma_tep` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT cho bảng `tep_nhat_ky`
--
ALTER TABLE `tep_nhat_ky`
  MODIFY `Ma_tep` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT cho bảng `thanh_toan`
--
ALTER TABLE `thanh_toan`
  MODIFY `Ma_thanh_toan` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT cho bảng `vai_tro`
--
ALTER TABLE `vai_tro`
  MODIFY `Ma_vai_tro` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Các ràng buộc cho các bảng đã đổ
--

--
-- Các ràng buộc cho bảng `bien_dong_kho`
--
ALTER TABLE `bien_dong_kho`
  ADD CONSTRAINT `fk_bdk_lo_hang` FOREIGN KEY (`Ma_lo_hang`) REFERENCES `lo_hang` (`Ma_lo_hang`),
  ADD CONSTRAINT `fk_bdk_nhan_vien` FOREIGN KEY (`Ma_nhan_vien`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`);

--
-- Các ràng buộc cho bảng `chi_tiet_don_hang`
--
ALTER TABLE `chi_tiet_don_hang`
  ADD CONSTRAINT `fk_ctdh_don_hang` FOREIGN KEY (`Ma_don_hang`) REFERENCES `don_hang` (`Ma_don_hang`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_ctdh_flash_sale` FOREIGN KEY (`Ma_ct_flash_sale`) REFERENCES `chi_tiet_flash_sale` (`Ma_ct_flash_sale`),
  ADD CONSTRAINT `fk_ctdh_san_pham` FOREIGN KEY (`Ma_san_pham`) REFERENCES `san_pham` (`Ma_san_pham`);

--
-- Các ràng buộc cho bảng `chi_tiet_flash_sale`
--
ALTER TABLE `chi_tiet_flash_sale`
  ADD CONSTRAINT `fk_ctfs_flash_sale` FOREIGN KEY (`Ma_flash_sale`) REFERENCES `chuong_trinh_flash_sale` (`Ma_flash_sale`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_ctfs_lo_hang` FOREIGN KEY (`Ma_lo_hang`) REFERENCES `lo_hang` (`Ma_lo_hang`);

--
-- Các ràng buộc cho bảng `chi_tiet_gio_hang`
--
ALTER TABLE `chi_tiet_gio_hang`
  ADD CONSTRAINT `fk_ctgh_gio_hang` FOREIGN KEY (`Ma_gio_hang`) REFERENCES `gio_hang` (`Ma_gio_hang`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_ctgh_san_pham` FOREIGN KEY (`Ma_san_pham`) REFERENCES `san_pham` (`Ma_san_pham`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `chi_tiet_goi`
--
ALTER TABLE `chi_tiet_goi`
  ADD CONSTRAINT `fk_ctg_goi` FOREIGN KEY (`Ma_goi`) REFERENCES `goi_dinh_ky` (`Ma_goi`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_ctg_san_pham` FOREIGN KEY (`Ma_san_pham`) REFERENCES `san_pham` (`Ma_san_pham`);

--
-- Các ràng buộc cho bảng `chung_nhan`
--
ALTER TABLE `chung_nhan`
  ADD CONSTRAINT `fk_cn_lo_hang` FOREIGN KEY (`Ma_lo_hang`) REFERENCES `lo_hang` (`Ma_lo_hang`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_cn_san_pham` FOREIGN KEY (`Ma_san_pham`) REFERENCES `san_pham` (`Ma_san_pham`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `chuong_trinh_flash_sale`
--
ALTER TABLE `chuong_trinh_flash_sale`
  ADD CONSTRAINT `fk_fs_sales` FOREIGN KEY (`Ma_sales_tao`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`);

--
-- Các ràng buộc cho bảng `dang_ky_goi`
--
ALTER TABLE `dang_ky_goi`
  ADD CONSTRAINT `fk_dkg_dia_chi` FOREIGN KEY (`Ma_dia_chi`) REFERENCES `dia_chi_giao_hang` (`Ma_dia_chi`),
  ADD CONSTRAINT `fk_dkg_goi` FOREIGN KEY (`Ma_goi`) REFERENCES `goi_dinh_ky` (`Ma_goi`),
  ADD CONSTRAINT `fk_dkg_nguoi_dung` FOREIGN KEY (`Ma_nguoi_dung`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`);

--
-- Các ràng buộc cho bảng `dia_chi_giao_hang`
--
ALTER TABLE `dia_chi_giao_hang`
  ADD CONSTRAINT `fk_dc_nguoi_dung` FOREIGN KEY (`Ma_nguoi_dung`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `diem_tich_luy`
--
ALTER TABLE `diem_tich_luy`
  ADD CONSTRAINT `fk_dtl_don_hang` FOREIGN KEY (`Ma_don_hang`) REFERENCES `don_hang` (`Ma_don_hang`),
  ADD CONSTRAINT `fk_dtl_nguoi_dung` FOREIGN KEY (`Ma_nguoi_dung`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`);

--
-- Các ràng buộc cho bảng `don_hang`
--
ALTER TABLE `don_hang`
  ADD CONSTRAINT `fk_dh_dang_ky_goi` FOREIGN KEY (`Ma_dang_ky_goi`) REFERENCES `dang_ky_goi` (`Ma_dang_ky`),
  ADD CONSTRAINT `fk_dh_dia_chi` FOREIGN KEY (`Ma_dia_chi`) REFERENCES `dia_chi_giao_hang` (`Ma_dia_chi`),
  ADD CONSTRAINT `fk_dh_don_goc` FOREIGN KEY (`Ma_don_goc`) REFERENCES `don_hang` (`Ma_don_hang`),
  ADD CONSTRAINT `fk_dh_khieu_nai` FOREIGN KEY (`Ma_khieu_nai`) REFERENCES `khieu_nai` (`Ma_khieu_nai`),
  ADD CONSTRAINT `fk_dh_nguoi_dung` FOREIGN KEY (`Ma_nguoi_dung`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`),
  ADD CONSTRAINT `fk_dh_nhan_vien` FOREIGN KEY (`Ma_nhan_vien_xac_nhan`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`);

--
-- Các ràng buộc cho bảng `giao_hang`
--
ALTER TABLE `giao_hang`
  ADD CONSTRAINT `fk_ghang_don_hang` FOREIGN KEY (`Ma_don_hang`) REFERENCES `don_hang` (`Ma_don_hang`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_ghang_nhan_vien` FOREIGN KEY (`Ma_nhan_vien_dieu_phoi`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`);

--
-- Các ràng buộc cho bảng `gio_hang`
--
ALTER TABLE `gio_hang`
  ADD CONSTRAINT `fk_gh_nguoi_dung` FOREIGN KEY (`Ma_nguoi_dung`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `hinh_anh_nong_trai`
--
ALTER TABLE `hinh_anh_nong_trai`
  ADD CONSTRAINT `fk_hant_nong_trai` FOREIGN KEY (`Ma_nong_trai`) REFERENCES `nong_trai` (`Ma_nong_trai`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `hinh_anh_san_pham`
--
ALTER TABLE `hinh_anh_san_pham`
  ADD CONSTRAINT `fk_hasp_san_pham` FOREIGN KEY (`Ma_san_pham`) REFERENCES `san_pham` (`Ma_san_pham`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `hoan_tien`
--
ALTER TABLE `hoan_tien`
  ADD CONSTRAINT `fk_ht_khieu_nai` FOREIGN KEY (`Ma_khieu_nai`) REFERENCES `khieu_nai` (`Ma_khieu_nai`),
  ADD CONSTRAINT `fk_ht_thanh_toan` FOREIGN KEY (`Ma_thanh_toan`) REFERENCES `thanh_toan` (`Ma_thanh_toan`);

--
-- Các ràng buộc cho bảng `ket_qua_kiem_dinh`
--
ALTER TABLE `ket_qua_kiem_dinh`
  ADD CONSTRAINT `fk_kqkd_nong_trai` FOREIGN KEY (`Ma_nong_trai`) REFERENCES `nong_trai` (`Ma_nong_trai`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `khieu_nai`
--
ALTER TABLE `khieu_nai`
  ADD CONSTRAINT `fk_kn_don_hang` FOREIGN KEY (`Ma_don_hang`) REFERENCES `don_hang` (`Ma_don_hang`),
  ADD CONSTRAINT `fk_kn_nguoi_dung` FOREIGN KEY (`Ma_nguoi_dung`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`),
  ADD CONSTRAINT `fk_kn_nhan_vien` FOREIGN KEY (`Ma_nhan_vien_xu_ly`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`);

--
-- Các ràng buộc cho bảng `lich_giao_dinh_ky`
--
ALTER TABLE `lich_giao_dinh_ky`
  ADD CONSTRAINT `fk_lgdk_dang_ky` FOREIGN KEY (`Ma_dang_ky`) REFERENCES `dang_ky_goi` (`Ma_dang_ky`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `lo_canh_tac`
--
ALTER TABLE `lo_canh_tac`
  ADD CONSTRAINT `fk_lct_mua_vu` FOREIGN KEY (`Ma_mua_vu`) REFERENCES `mua_vu` (`Ma_mua_vu`),
  ADD CONSTRAINT `fk_lct_san_pham` FOREIGN KEY (`Ma_san_pham`) REFERENCES `san_pham` (`Ma_san_pham`);

--
-- Các ràng buộc cho bảng `lo_hang`
--
ALTER TABLE `lo_hang`
  ADD CONSTRAINT `fk_lh_lo_canh_tac` FOREIGN KEY (`Ma_lo_canh_tac`) REFERENCES `lo_canh_tac` (`Ma_lo_canh_tac`),
  ADD CONSTRAINT `fk_lh_nhan_vien` FOREIGN KEY (`Ma_nhan_vien_phu_trach`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`);

--
-- Các ràng buộc cho bảng `ma_qr_truy_xuat`
--
ALTER TABLE `ma_qr_truy_xuat`
  ADD CONSTRAINT `fk_qr_lo_hang` FOREIGN KEY (`Ma_lo_hang`) REFERENCES `lo_hang` (`Ma_lo_hang`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_qr_nhan_vien` FOREIGN KEY (`Ma_nhan_vien_tao`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`);

--
-- Các ràng buộc cho bảng `mua_vu`
--
ALTER TABLE `mua_vu`
  ADD CONSTRAINT `fk_mv_nong_trai` FOREIGN KEY (`Ma_nong_trai`) REFERENCES `nong_trai` (`Ma_nong_trai`);

--
-- Các ràng buộc cho bảng `nguoi_dung`
--
ALTER TABLE `nguoi_dung`
  ADD CONSTRAINT `fk_nd_vai_tro` FOREIGN KEY (`Ma_vai_tro`) REFERENCES `vai_tro` (`Ma_vai_tro`);

--
-- Các ràng buộc cho bảng `nhat_ky_canh_tac`
--
ALTER TABLE `nhat_ky_canh_tac`
  ADD CONSTRAINT `fk_nk_lo_canh_tac` FOREIGN KEY (`Ma_lo_canh_tac`) REFERENCES `lo_canh_tac` (`Ma_lo_canh_tac`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_nk_nhan_vien` FOREIGN KEY (`Ma_nhan_vien`) REFERENCES `nguoi_dung` (`Ma_nguoi_dung`);

--
-- Các ràng buộc cho bảng `phan_bo_lo_hang`
--
ALTER TABLE `phan_bo_lo_hang`
  ADD CONSTRAINT `fk_pblh_ct_don_hang` FOREIGN KEY (`Ma_ct_don_hang`) REFERENCES `chi_tiet_don_hang` (`Ma_ct_don_hang`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_pblh_lo_hang` FOREIGN KEY (`Ma_lo_hang`) REFERENCES `lo_hang` (`Ma_lo_hang`);

--
-- Các ràng buộc cho bảng `san_pham`
--
ALTER TABLE `san_pham`
  ADD CONSTRAINT `fk_sp_danh_muc` FOREIGN KEY (`Ma_danh_muc`) REFERENCES `danh_muc` (`Ma_danh_muc`),
  ADD CONSTRAINT `fk_sp_nong_trai` FOREIGN KEY (`Ma_nong_trai`) REFERENCES `nong_trai` (`Ma_nong_trai`);

--
-- Các ràng buộc cho bảng `tep_bang_chung`
--
ALTER TABLE `tep_bang_chung`
  ADD CONSTRAINT `fk_tbc_khieu_nai` FOREIGN KEY (`Ma_khieu_nai`) REFERENCES `khieu_nai` (`Ma_khieu_nai`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `tep_nhat_ky`
--
ALTER TABLE `tep_nhat_ky`
  ADD CONSTRAINT `fk_tnk_nhat_ky` FOREIGN KEY (`Ma_nhat_ky`) REFERENCES `nhat_ky_canh_tac` (`Ma_nhat_ky`) ON DELETE CASCADE;

--
-- Các ràng buộc cho bảng `thanh_toan`
--
ALTER TABLE `thanh_toan`
  ADD CONSTRAINT `fk_tt_dang_ky_goi` FOREIGN KEY (`Ma_dang_ky_goi`) REFERENCES `dang_ky_goi` (`Ma_dang_ky`),
  ADD CONSTRAINT `fk_tt_don_hang` FOREIGN KEY (`Ma_don_hang`) REFERENCES `don_hang` (`Ma_don_hang`);

--
-- Các ràng buộc cho bảng `vai_tro_quyen`
--
ALTER TABLE `vai_tro_quyen`
  ADD CONSTRAINT `fk_vtq_quyen` FOREIGN KEY (`Ma_quyen`) REFERENCES `quyen` (`Ma_quyen`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_vtq_vai_tro` FOREIGN KEY (`Ma_vai_tro`) REFERENCES `vai_tro` (`Ma_vai_tro`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
