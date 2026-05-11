/*
Phần A
1. Input / Output
Input
IN p_patient_id
IN p_product_id
IN p_quantity

Output
OUT p_message

2. Luồng xử lý
	START TRANSACTION
	Lấy giá và tồn kho sản phẩm
	Kiểm tra đủ hàng không
	Lấy thông tin ví
	Kiểm tra ví có bị khóa không
	Tính tổng tiền
	Kiểm tra đủ tiền không
	Trừ kho
	Trừ tiền ví
	COMMIT
Nếu lỗi:
	ROLLBACK
	báo lỗi
*/

-- phần B
DELIMITER $$
CREATE PROCEDURE ProcessEquipmentPurchase(
    IN p_patient_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_total DECIMAL(18,2);
    DECLARE v_balance DECIMAL(18,2);
    DECLARE v_status VARCHAR(20);
    START TRANSACTION;
    SELECT stock, price
    INTO v_stock, v_price
    FROM Products
    WHERE product_id = p_product_id;
    IF p_quantity > v_stock THEN
        ROLLBACK;
        SET p_message = 'Thất bại: Kho không đủ sản phẩm';
    ELSE
        SET v_total = p_quantity * v_price;
        SELECT balance, status
        INTO v_balance, v_status
        FROM Wallets
        WHERE patient_id = p_patient_id;
        IF v_status = 'Inactive' THEN
            ROLLBACK;
            SET p_message = 'Thất bại: Ví đang bị khóa';
        ELSE
            IF v_total > v_balance THEN
                ROLLBACK;
                SET p_message = 'Thất bại: Số dư ví không đủ';
            ELSE
                UPDATE Products
                SET stock = stock - p_quantity
                WHERE product_id = p_product_id;
                UPDATE Wallets
                SET balance = balance - v_total
                WHERE patient_id = p_patient_id;
                COMMIT;
                SET p_message = 'Thành công: Đã xử lý đơn hàng';
            END IF;
        END IF;
    END IF;
END $$
DELIMITER ;