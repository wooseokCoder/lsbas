DELIMITER //

-- Procedure for Notification.selectBordList
DROP PROCEDURE IF EXISTS sp_Notification_selectBordList;
CREATE PROCEDURE sp_Notification_selectBordList(IN p_bordGrup TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    CALL sp_select_user_noti(p_sysId, p_gsUserId, p_bordGrup);
END //

-- Procedure for Notification.updateNotiRead
DROP PROCEDURE IF EXISTS sp_Notification_updateNotiRead;
CREATE PROCEDURE sp_Notification_updateNotiRead(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    SET @sql = '';
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

DELIMITER ;
