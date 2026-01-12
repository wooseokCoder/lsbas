DELIMITER //

-- Procedure for Address.search
DROP PROCEDURE IF EXISTS sp_Address_search;
CREATE PROCEDURE sp_Address_search(IN p_bordGrup TEXT, IN p_end TEXT, IN p_gsSorts TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_tgtUserName TEXT, IN p_tgtUserRmk TEXT, IN p_tgtVndrCode TEXT, IN p_tgtVndrName TEXT, IN p_userId TEXT)
BEGIN
    SET @sql = '';
    IF p_start IS NOT NULL and p_end IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' SELECT *
              FROM (
                    SELECT X.*
                      FROM (
                            SELECT Z1.*, @rownum := @rownum+1 as RNUM
                              FROM ( ');
    END IF;
    SET @sql = CONCAT(@sql, ' SELECT
         SYS_ID        AS "sysId"
        ,BORD_GRUP     AS "bordGrup"
        ,USER_ID       AS "userId"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "chngDate"
        ,TGT_USER_ID   AS "tgtUserId"
        ,TGT_USER_NAME AS "tgtUserName"
        ,TGT_USER_RMK  AS "tgtUserRmk"
        ,TGT_VNDR_CODE AS "tgtVndrCode"
        ,TGT_VNDR_NAME AS "tgtVndrName" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD_ADDR A
         WHERE
            SYS_ID    = ', QUOTE(p_sysId), '
        AND BORD_GRUP = ', QUOTE(p_bordGrup), '
        AND USER_ID   = ', QUOTE(p_userId), ' ');
    IF p_tgtUserId   IS NOT NULL AND p_tgtUserId   != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_USER_ID   = ', QUOTE(p_tgtUserId), ' ');
    END IF;
    IF p_tgtUserName IS NOT NULL AND p_tgtUserName != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_USER_NAME = ', QUOTE(p_tgtUserName), ' ');
    END IF;
    IF p_tgtUserRmk  IS NOT NULL AND p_tgtUserRmk  != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_USER_RMK  = ', QUOTE(p_tgtUserRmk), ' ');
    END IF;
    IF p_tgtVndrCode IS NOT NULL AND p_tgtVndrCode != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_VNDR_CODE = ', QUOTE(p_tgtVndrCode), ' ');
    END IF;
    IF p_tgtVndrName IS NOT NULL AND p_tgtVndrName != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_VNDR_NAME = ', QUOTE(p_tgtVndrName), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ORDER
            BY ');
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' A.REGI_DATE DESC
		  ,A.CHNG_DATE DESC ');
    END IF;
    IF p_start IS NOT NULL and p_end IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' ) Z1, (SELECT @rownum:=0 ) Z2
                           ) X
                     WHERE RNUM <  ', QUOTE(p_end), '
                   ) X
             WHERE RNUM >=  ', QUOTE(p_start), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Address.searchCount
DROP PROCEDURE IF EXISTS sp_Address_searchCount;
CREATE PROCEDURE sp_Address_searchCount(IN p_bordGrup TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_tgtUserName TEXT, IN p_tgtUserRmk TEXT, IN p_tgtVndrCode TEXT, IN p_tgtVndrName TEXT, IN p_userId TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD_ADDR A
         WHERE
            SYS_ID    = ', QUOTE(p_sysId), '
        AND BORD_GRUP = ', QUOTE(p_bordGrup), '
        AND USER_ID   = ', QUOTE(p_userId), ' ');
    IF p_tgtUserId   IS NOT NULL AND p_tgtUserId   != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_USER_ID   = ', QUOTE(p_tgtUserId), ' ');
    END IF;
    IF p_tgtUserName IS NOT NULL AND p_tgtUserName != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_USER_NAME = ', QUOTE(p_tgtUserName), ' ');
    END IF;
    IF p_tgtUserRmk  IS NOT NULL AND p_tgtUserRmk  != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_USER_RMK  = ', QUOTE(p_tgtUserRmk), ' ');
    END IF;
    IF p_tgtVndrCode IS NOT NULL AND p_tgtVndrCode != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_VNDR_CODE = ', QUOTE(p_tgtVndrCode), ' ');
    END IF;
    IF p_tgtVndrName IS NOT NULL AND p_tgtVndrName != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_VNDR_NAME = ', QUOTE(p_tgtVndrName), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Address.select
DROP PROCEDURE IF EXISTS sp_Address_select;
CREATE PROCEDURE sp_Address_select(IN p_bordGrup TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_userId TEXT)
BEGIN
    SELECT
         SYS_ID        AS "sysId"
        ,BORD_GRUP     AS "bordGrup"
        ,USER_ID       AS "userId"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "chngDate"
        ,TGT_USER_ID   AS "tgtUserId"
        ,TGT_USER_NAME AS "tgtUserName"
        ,TGT_USER_RMK  AS "tgtUserRmk"
        ,TGT_VNDR_CODE AS "tgtVndrCode"
        ,TGT_VNDR_NAME AS "tgtVndrName"

          FROM SYS_BORD_ADDR A
         WHERE SYS_ID      = p_sysId
           AND BORD_GRUP   = p_bordGrup
           AND USER_ID     = p_userId
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Address.insert
DROP PROCEDURE IF EXISTS sp_Address_insert;
CREATE PROCEDURE sp_Address_insert(IN p_bordGrup TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_tgtUserName TEXT, IN p_tgtUserRmk TEXT, IN p_tgtVndrCode TEXT, IN p_tgtVndrName TEXT, IN p_userId TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' INSERT
          INTO SYS_BORD_ADDR
             (
           SYS_ID
         , BORD_GRUP
         , USER_ID
         , REGI_ID
         , REGI_DATE
         , CHNG_ID
         , CHNG_DATE
         , TGT_USER_ID
         , TGT_USER_NAME ');
    IF p_tgtUserRmk  IS NOT NULL AND p_tgtUserRmk  != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_USER_RMK ');
    END IF;
    IF p_tgtVndrCode IS NOT NULL AND p_tgtVndrCode != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_VNDR_CODE ');
    END IF;
    IF p_tgtVndrName IS NOT NULL AND p_tgtVndrName != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_VNDR_NAME ');
    END IF;
    SET @sql = CONCAT(@sql, ' )
        VALUES
             (
           ', QUOTE(p_sysId), '
         , ', QUOTE(p_bordGrup), '
         , ', QUOTE(p_userId), '
         , ', QUOTE(p_gsUserId), '
         , NOW()
         , ', QUOTE(p_gsUserId), '
         , NOW()
         , ', QUOTE(p_tgtUserId), '
         , ', QUOTE(p_tgtUserName), ' ');
    IF p_tgtUserRmk  IS NOT NULL AND p_tgtUserRmk  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_tgtUserRmk), ' ');
    END IF;
    IF p_tgtVndrCode IS NOT NULL AND p_tgtVndrCode != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_tgtVndrCode), ' ');
    END IF;
    IF p_tgtVndrName IS NOT NULL AND p_tgtVndrName != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_tgtVndrName), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Address.update
DROP PROCEDURE IF EXISTS sp_Address_update;
CREATE PROCEDURE sp_Address_update(IN p_bordGrup TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_tgtUserName TEXT, IN p_tgtUserRmk TEXT, IN p_tgtVndrCode TEXT, IN p_tgtVndrName TEXT, IN p_userId TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD_ADDR
           SET
           CHNG_ID   = ', QUOTE(p_gsUserId), '
         , CHNG_DATE = NOW() ');
    IF p_tgtUserName IS NOT NULL AND p_tgtUserName != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_USER_NAME = ', QUOTE(p_tgtUserName), ' ');
    END IF;
    IF p_tgtUserRmk  IS NOT NULL AND p_tgtUserRmk  != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_USER_RMK  = ', QUOTE(p_tgtUserRmk), ' ');
    END IF;
    IF p_tgtVndrCode IS NOT NULL AND p_tgtVndrCode != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_VNDR_CODE = ', QUOTE(p_tgtVndrCode), ' ');
    END IF;
    IF p_tgtVndrName IS NOT NULL AND p_tgtVndrName != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_VNDR_NAME = ', QUOTE(p_tgtVndrName), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID      = ', QUOTE(p_sysId), '
           AND BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND USER_ID     = ', QUOTE(p_userId), '
           AND TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Address.delete
DROP PROCEDURE IF EXISTS sp_Address_delete;
CREATE PROCEDURE sp_Address_delete(IN p_bordGrup TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_userId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD_ADDR
         WHERE SYS_ID      = p_sysId
           AND BORD_GRUP   = p_bordGrup
           AND USER_ID     = p_userId
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Address.searchGroup
DROP PROCEDURE IF EXISTS sp_Address_searchGroup;
CREATE PROCEDURE sp_Address_searchGroup(IN p_bordGrup TEXT, IN p_end TEXT, IN p_gsSorts TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtGrupName TEXT, IN p_userId TEXT)
BEGIN
    SET @sql = '';
    IF p_start IS NOT NULL and p_end IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' SELECT *
              FROM (
                    SELECT X.*
                      FROM (
                            SELECT Z1.*, @rownum := @rownum+1 as RNUM
                              FROM ( ');
    END IF;
    SET @sql = CONCAT(@sql, ' SELECT
         SYS_ID        AS "sysId"
        ,BORD_GRUP     AS "bordGrup"
        ,USER_ID       AS "userId"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "chngDate"
        ,TGT_GRUP_ID   AS "tgtGrupId"
        ,TGT_GRUP_NAME AS "tgtGrupName"
        ,TGT_GRUP_RMK  AS "tgtGrupRmk" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD_GRUP A
         WHERE
            SYS_ID        = ', QUOTE(p_sysId), '
        AND BORD_GRUP     = ', QUOTE(p_bordGrup), '
        AND USER_ID       = ', QUOTE(p_userId), ' ');
    IF p_tgtGrupId   IS NOT NULL AND p_tgtGrupId   != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_GRUP_ID   = ', QUOTE(p_tgtGrupId), ' ');
    END IF;
    IF p_tgtGrupName IS NOT NULL AND p_tgtGrupName != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_GRUP_NAME = ', QUOTE(p_tgtGrupName), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ORDER
            BY ');
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' A.REGI_DATE DESC
		  ,A.CHNG_DATE DESC ');
    END IF;
    IF p_start IS NOT NULL and p_end IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' ) Z1, (SELECT @rownum:=0 ) Z2
                           ) X
                     WHERE RNUM <  ', QUOTE(p_end), '
                   ) X
             WHERE RNUM >=  ', QUOTE(p_start), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Address.searchGroupCount
DROP PROCEDURE IF EXISTS sp_Address_searchGroupCount;
CREATE PROCEDURE sp_Address_searchGroupCount(IN p_bordGrup TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtGrupName TEXT, IN p_userId TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD_GRUP A
         WHERE
            SYS_ID        = ', QUOTE(p_sysId), '
        AND BORD_GRUP     = ', QUOTE(p_bordGrup), '
        AND USER_ID       = ', QUOTE(p_userId), ' ');
    IF p_tgtGrupId   IS NOT NULL AND p_tgtGrupId   != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_GRUP_ID   = ', QUOTE(p_tgtGrupId), ' ');
    END IF;
    IF p_tgtGrupName IS NOT NULL AND p_tgtGrupName != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_GRUP_NAME = ', QUOTE(p_tgtGrupName), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Address.selectGroup
DROP PROCEDURE IF EXISTS sp_Address_selectGroup;
CREATE PROCEDURE sp_Address_selectGroup(IN p_sysId TEXT, IN p_tgtGrupId TEXT)
BEGIN
    SELECT
         SYS_ID        AS "sysId"
        ,BORD_GRUP     AS "bordGrup"
        ,USER_ID       AS "userId"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "chngDate"
        ,TGT_GRUP_ID   AS "tgtGrupId"
        ,TGT_GRUP_NAME AS "tgtGrupName"
        ,TGT_GRUP_RMK  AS "tgtGrupRmk"

          FROM SYS_BORD_GRUP A
         WHERE SYS_ID      = p_sysId
           AND TGT_GRUP_ID = p_tgtGrupId;
END //

-- Procedure for Address.insertGroup
DROP PROCEDURE IF EXISTS sp_Address_insertGroup;
CREATE PROCEDURE sp_Address_insertGroup(IN p_bordGrup TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtGrupName TEXT, IN p_tgtGrupRmk TEXT, IN p_userId TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' INSERT
          INTO SYS_BORD_GRUP
             ( SYS_ID
	         , BORD_GRUP
	         , USER_ID
	         , REGI_ID
	         , REGI_DATE
	         , CHNG_ID
	         , CHNG_DATE
	         , TGT_GRUP_ID
	         , TGT_GRUP_NAME ');
    IF p_tgtGrupRmk  IS NOT NULL AND p_tgtGrupRmk  != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_GRUP_RMK ');
    END IF;
    SET @sql = CONCAT(@sql, ' )
        VALUES
             ( ', QUOTE(p_sysId), '
	         , ', QUOTE(p_bordGrup), '
	         , ', QUOTE(p_userId), '
	         , ', QUOTE(p_gsUserId), '
	         , NOW()
	         , ', QUOTE(p_gsUserId), '
	         , NOW()
	         , ', QUOTE(p_tgtGrupId), '
	         , ', QUOTE(p_tgtGrupName), ' ');
    IF p_tgtGrupRmk  IS NOT NULL AND p_tgtGrupRmk  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_tgtGrupRmk), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Address.updateGroup
DROP PROCEDURE IF EXISTS sp_Address_updateGroup;
CREATE PROCEDURE sp_Address_updateGroup(IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtGrupName TEXT, IN p_tgtGrupRmk TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD_GRUP
           SET CHNG_ID       = ', QUOTE(p_gsUserId), '
	         , CHNG_DATE     = NOW() ');
    IF p_tgtGrupName IS NOT NULL AND p_tgtGrupName != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_GRUP_NAME = ', QUOTE(p_tgtGrupName), ' ');
    END IF;
    IF p_tgtGrupRmk  IS NOT NULL AND p_tgtGrupRmk  != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_GRUP_RMK  = ', QUOTE(p_tgtGrupRmk), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID      = ', QUOTE(p_sysId), '
           AND TGT_GRUP_ID = ', QUOTE(p_tgtGrupId), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Address.deleteGroup
DROP PROCEDURE IF EXISTS sp_Address_deleteGroup;
CREATE PROCEDURE sp_Address_deleteGroup(IN p_sysId TEXT, IN p_tgtGrupId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD_GRUP
         WHERE SYS_ID      = p_sysId
           AND TGT_GRUP_ID = p_tgtGrupId;
END //

-- Procedure for Address.searchGroupItem
DROP PROCEDURE IF EXISTS sp_Address_searchGroupItem;
CREATE PROCEDURE sp_Address_searchGroupItem(IN p_end TEXT, IN p_gsSorts TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtUserId TEXT)
BEGIN
    SET @sql = '';
    IF p_start IS NOT NULL and p_end IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' SELECT *
              FROM (
                    SELECT X.*
                      FROM (
                            SELECT Z1.*, @rownum := @rownum+1 as RNUM
                              FROM ( ');
    END IF;
    SET @sql = CONCAT(@sql, ' SELECT
         SYS_ID        AS "sysId"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "chngDate"
        ,TGT_GRUP_ID   AS "tgtGrupId"
        ,TGT_USER_ID   AS "tgtUserId"
        ,TGT_USER_NAME AS "tgtUserName"
        ,TGT_VNDR_CODE AS "tgtVndrCode"
        ,TGT_VNDR_NAME AS "tgtVndrName" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD_ITEM A
         WHERE SYS_ID      = ', QUOTE(p_sysId), ' ');
    IF p_tgtGrupId IS NOT NULL AND p_tgtGrupId != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_GRUP_ID = ', QUOTE(p_tgtGrupId), ' ');
    END IF;
    IF p_tgtUserId IS NOT NULL AND p_tgtUserId != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ORDER
            BY ');
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' A.REGI_DATE DESC
		  ,A.CHNG_DATE DESC ');
    END IF;
    IF p_start IS NOT NULL and p_end IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' ) Z1, (SELECT @rownum:=0 ) Z2
                           ) X
                     WHERE RNUM <  ', QUOTE(p_end), '
                   ) X
             WHERE RNUM >=  ', QUOTE(p_start), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Address.searchGroupItemCount
DROP PROCEDURE IF EXISTS sp_Address_searchGroupItemCount;
CREATE PROCEDURE sp_Address_searchGroupItemCount(IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtUserId TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD_ITEM A
         WHERE SYS_ID      = ', QUOTE(p_sysId), ' ');
    IF p_tgtGrupId IS NOT NULL AND p_tgtGrupId != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_GRUP_ID = ', QUOTE(p_tgtGrupId), ' ');
    END IF;
    IF p_tgtUserId IS NOT NULL AND p_tgtUserId != '' THEN
        SET @sql = CONCAT(@sql, ' AND TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Address.selectGroupItem
DROP PROCEDURE IF EXISTS sp_Address_selectGroupItem;
CREATE PROCEDURE sp_Address_selectGroupItem(IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtUserId TEXT)
BEGIN
    SELECT
         SYS_ID        AS "sysId"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "chngDate"
        ,TGT_GRUP_ID   AS "tgtGrupId"
        ,TGT_USER_ID   AS "tgtUserId"
        ,TGT_USER_NAME AS "tgtUserName"
        ,TGT_VNDR_CODE AS "tgtVndrCode"
        ,TGT_VNDR_NAME AS "tgtVndrName"

          FROM SYS_BORD_ITEM A
         WHERE SYS_ID      = p_sysId
           AND TGT_GRUP_ID = p_tgtGrupId
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Address.insertGroupItem
DROP PROCEDURE IF EXISTS sp_Address_insertGroupItem;
CREATE PROCEDURE sp_Address_insertGroupItem(IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtUserId TEXT, IN p_tgtUserName TEXT, IN p_tgtVndrCode TEXT, IN p_tgtVndrName TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' INSERT
          INTO SYS_BORD_ITEM
             ( SYS_ID
	         , TGT_GRUP_ID
	         , TGT_USER_ID
	         , TGT_USER_NAME ');
    IF p_tgtVndrCode IS NOT NULL AND p_tgtVndrCode != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_VNDR_CODE ');
    END IF;
    IF p_tgtVndrName IS NOT NULL AND p_tgtVndrName != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_VNDR_NAME ');
    END IF;
    SET @sql = CONCAT(@sql, ' , REGI_ID
	         , REGI_DATE
	         , CHNG_ID
	         , CHNG_DATE
             )
        VALUES
             ( ', QUOTE(p_sysId), '
	         , ', QUOTE(p_tgtGrupId), '
	         , ', QUOTE(p_tgtUserId), '
	         , ', QUOTE(p_tgtUserName), ' ');
    IF p_tgtVndrCode IS NOT NULL AND p_tgtVndrCode != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_tgtVndrCode), ' ');
    END IF;
    IF p_tgtVndrName IS NOT NULL AND p_tgtVndrName != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_tgtVndrName), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' , ', QUOTE(p_gsUserId), '
	         , NOW()
	         , ', QUOTE(p_gsUserId), '
	         , NOW()
             ) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Address.updateGroupItem
DROP PROCEDURE IF EXISTS sp_Address_updateGroupItem;
CREATE PROCEDURE sp_Address_updateGroupItem(IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtUserId TEXT, IN p_tgtUserName TEXT, IN p_tgtVndrCode TEXT, IN p_tgtVndrName TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD_ITEM
           SET CHNG_ID       = ', QUOTE(p_gsUserId), '
	         , CHNG_DATE     = NOW() ');
    IF p_tgtUserName IS NOT NULL AND p_tgtUserName != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_USER_NAME = ', QUOTE(p_tgtUserName), ' ');
    END IF;
    IF p_tgtVndrCode IS NOT NULL AND p_tgtVndrCode != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_VNDR_CODE = ', QUOTE(p_tgtVndrCode), ' ');
    END IF;
    IF p_tgtVndrName IS NOT NULL AND p_tgtVndrName != '' THEN
        SET @sql = CONCAT(@sql, ' , TGT_VNDR_NAME = ', QUOTE(p_tgtVndrName), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID      = ', QUOTE(p_sysId), '
           AND TGT_GRUP_ID = ', QUOTE(p_tgtGrupId), '
           AND TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Address.deleteGroupItemAll
DROP PROCEDURE IF EXISTS sp_Address_deleteGroupItemAll;
CREATE PROCEDURE sp_Address_deleteGroupItemAll(IN p_sysId TEXT, IN p_tgtGrupId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD_ITEM
         WHERE SYS_ID      = p_sysId
           AND TGT_GRUP_ID = p_tgtGrupId;
END //

DELIMITER ;
