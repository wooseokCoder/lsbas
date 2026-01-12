DELIMITER //

-- Procedure for BoardManagement.search
DROP PROCEDURE IF EXISTS sp_BoardManagement_search;
CREATE PROCEDURE sp_BoardManagement_search(IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_codeGrup TEXT, IN p_end TEXT, IN p_gsLang TEXT, IN p_gsSorts TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_useFlag TEXT)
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
       A.SYS_ID AS "sysId"
     , A.BORD_GRUP AS "bordGrup"
     , fn_get_code_name(''BORD_GRUP'',A.BORD_GRUP, ', QUOTE(p_gsLang), ') AS "codeName"
     , A.BORD_NO AS "bordNo"
     , A.BORD_TITLE AS "bordTitle"
     , A.BORD_TYPE AS "bordType"
     , A.BORD_BGN AS "bordBgn"
     , A.BORD_END AS "bordEnd"
     , A.READ_CNT AS "readCnt"
     , A.BORD_SEQ AS "bordSeq"
     , A.USE_FLAG AS "useFlag"
     , A.REGI_ID AS "regiId"
     , DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')  AS "regiDate"
     , A.CHNG_ID AS "chngId"
     , DATE_FORMAT(A.CHNG_DATE,''%Y-%m-%d %H:%i:%s'')  AS "chngDate"
     , A.BORD_PNO AS "bordPno"
     , A.OPEN_TYPE AS "openType" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
        AND A.USE_FLAG = ''Y''
        AND A.BORD_TYPE = ''ALL'' ');
    IF p_codeGrup   IS NOT NULL AND p_codeGrup   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_GRUP   = ( CASE WHEN ', QUOTE(p_codeGrup), ' = ''ALL'' THEN BORD_GRUP ELSE ', QUOTE(p_codeGrup), ' END ) ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_regiId    IS NOT NULL AND p_regiId    != '' THEN
        SET @sql = CONCAT(@sql, ' AND REGI_ID    = ', QUOTE(p_regiId), ' ');
    END IF;
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TITLE LIKE CONCAT(''%'',', QUOTE(p_bordTitle), ',''%'') ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TEXT  LIKE CONCAT(''%'',', QUOTE(p_bordText), ',''%'') ');
    END IF;
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_BGN   = ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_END   = ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' AND OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(searchText) and @com.wsc.framework.utils.MybatisUtils@notEmpty(searchKey)
       Content: <choose><when test="searchKey == 'S01'">
				AND A.BORD_TITLE LIKE CONCAT('%',#{searchText},'%')
			</when><when test="searchKey == 'S02'">
				AND A.BORD_TEXT  LIKE CONCAT('%',#{searchText},'%')
			</when><when test="searchKey == 'S03'">
				AND EXISTS (
				    SELECT 1
				      FROM SYS_USER
				     WHERE SYS_ID  = A.SYS_ID
				       AND USER_ID = A.REGI_ID
				       AND USER_NAME LIKE CONCAT('%',#{searchText},'%')
				    )
			</when><otherwise>
			</otherwise></choose>
    */
    SET @sql = CONCAT(@sql, ' ORDER
            BY ');
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' A.REGI_DATE DESC, A.BORD_SEQ ASC ');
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

-- Procedure for BoardManagement.searchCount
DROP PROCEDURE IF EXISTS sp_BoardManagement_searchCount;
CREATE PROCEDURE sp_BoardManagement_searchCount(IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_codeGrup TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_useFlag TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
        AND A.USE_FLAG = ''Y''
        AND A.BORD_TYPE = ''ALL'' ');
    IF p_codeGrup   IS NOT NULL AND p_codeGrup   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_GRUP   = ( CASE WHEN ', QUOTE(p_codeGrup), ' = ''ALL'' THEN BORD_GRUP ELSE ', QUOTE(p_codeGrup), ' END ) ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_regiId    IS NOT NULL AND p_regiId    != '' THEN
        SET @sql = CONCAT(@sql, ' AND REGI_ID    = ', QUOTE(p_regiId), ' ');
    END IF;
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TITLE LIKE CONCAT(''%'',', QUOTE(p_bordTitle), ',''%'') ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TEXT  LIKE CONCAT(''%'',', QUOTE(p_bordText), ',''%'') ');
    END IF;
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_BGN   = ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_END   = ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' AND OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(searchText) and @com.wsc.framework.utils.MybatisUtils@notEmpty(searchKey)
       Content: <choose><when test="searchKey == 'S01'">
				AND A.BORD_TITLE LIKE CONCAT('%',#{searchText},'%')
			</when><when test="searchKey == 'S02'">
				AND A.BORD_TEXT  LIKE CONCAT('%',#{searchText},'%')
			</when><when test="searchKey == 'S03'">
				AND EXISTS (
				    SELECT 1
				      FROM SYS_USER
				     WHERE SYS_ID  = A.SYS_ID
				       AND USER_ID = A.REGI_ID
				       AND USER_NAME LIKE CONCAT('%',#{searchText},'%')
				    )
			</when><otherwise>
			</otherwise></choose>
    */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for BoardManagement.select
DROP PROCEDURE IF EXISTS sp_BoardManagement_select;
CREATE PROCEDURE sp_BoardManagement_select(IN p_boardSeq TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsLang TEXT, IN p_sysId TEXT)
BEGIN
    SELECT
       A.SYS_ID AS "sysId"
     , A.BORD_GRUP AS "bordGrup"
     , fn_get_code_name('BORD_GRUP',A.BORD_GRUP, p_gsLang) AS "codeName"
     , A.BORD_NO AS "bordNo"
     , A.BORD_TITLE AS "bordTitle"
     , A.BORD_TYPE AS "bordType"
     , A.BORD_BGN AS "bordBgn"
     , A.BORD_END AS "bordEnd"
     , A.READ_CNT AS "readCnt"
     , A.BORD_SEQ AS "bordSeq"
     , A.USE_FLAG AS "useFlag"
     , A.REGI_ID AS "regiId"
     , DATE_FORMAT(A.REGI_DATE,'%Y-%m-%d %H:%i:%s')  AS "regiDate"
     , A.CHNG_ID AS "chngId"
     , DATE_FORMAT(A.CHNG_DATE,'%Y-%m-%d %H:%i:%s')  AS "chngDate"
     , A.BORD_PNO AS "bordPno"
     , A.OPEN_TYPE AS "openType"

              ,BORD_TEXT  AS "bordText"
          FROM SYS_BORD A
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup
           AND BORD_SEQ = p_boardSeq;
END //

-- Procedure for BoardManagement.insert
DROP PROCEDURE IF EXISTS sp_BoardManagement_insert;
CREATE PROCEDURE sp_BoardManagement_insert()
BEGIN
    ;
END //

-- Procedure for BoardManagement.update
DROP PROCEDURE IF EXISTS sp_BoardManagement_update;
CREATE PROCEDURE sp_BoardManagement_update(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordSeq TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET
	BORD_SEQ = p_bordSeq

         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for BoardManagement.delete
DROP PROCEDURE IF EXISTS sp_BoardManagement_delete;
CREATE PROCEDURE sp_BoardManagement_delete(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for BoardManagement.getBordTypeCode
DROP PROCEDURE IF EXISTS sp_BoardManagement_getBordTypeCode;
CREATE PROCEDURE sp_BoardManagement_getBordTypeCode(IN p_sysId TEXT)
BEGIN
    SELECT CODE_CD AS "codeCd"
		     , CODE_NAME AS "codeName"
		  FROM SYS_CODE
		 WHERE SYS_ID=p_sysId
		   AND CODE_GRUP = 'BORD_GRUP'
		   AND USE_FLAG = 'Y'
		 ORDER BY SORT_SEQ ASC;
END //

DELIMITER ;
