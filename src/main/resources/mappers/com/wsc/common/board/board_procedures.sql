DELIMITER //

-- Procedure for reference.search
DROP PROCEDURE IF EXISTS sp_reference_search;
CREATE PROCEDURE sp_reference_search(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN ''open''
		      ELSE ''closed''
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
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
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' A.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for reference.searchCount
DROP PROCEDURE IF EXISTS sp_reference_searchCount;
CREATE PROCEDURE sp_reference_searchCount(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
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
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for reference.select
DROP PROCEDURE IF EXISTS sp_reference_select;
CREATE PROCEDURE sp_reference_select(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT
         SYS_ID        AS "sysId"
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN 'open'
		      ELSE 'closed'
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"

              ,BORD_TEXT  AS "bordText"
          FROM SYS_BORD A
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for reference.insert
DROP PROCEDURE IF EXISTS sp_reference_insert;
CREATE PROCEDURE sp_reference_insert(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' INSERT
          INTO SYS_BORD
             (
           SYS_ID
         , BORD_NO
         , BORD_GRUP
         , BORD_TITLE
         , READ_CNT
         , BORD_SEQ
         , USE_FLAG
         , REGI_ID
         , REGI_DATE
         , CHNG_ID
         , CHNG_DATE ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_PNO ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT ');
    END IF;
    SET @sql = CONCAT(@sql, ' )
        VALUES
             (
           ', QUOTE(p_sysId), '
         , ', QUOTE(p_bordNo), '
         , ', QUOTE(p_bordGrup), '
         , ', QUOTE(p_bordTitle), '
         , 0
         , 999999999
         , ''Y''
         , ', QUOTE(p_gsUserId), '
         , NOW()
         , ', QUOTE(p_gsUserId), '
         , NOW() ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordPno), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_openType), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordText), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for reference.update
DROP PROCEDURE IF EXISTS sp_reference_update;
CREATE PROCEDURE sp_reference_update(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordSeq TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_readCnt TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD
           SET
           CHNG_ID   = ', QUOTE(p_gsUserId), '
         , CHNG_DATE = NOW() ');
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TITLE = ', QUOTE(p_bordTitle), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT  = ', QUOTE(p_bordText), ' ');
    END IF;
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN   = ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END   = ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_readCnt   IS NOT NULL AND p_readCnt   != '' THEN
        SET @sql = CONCAT(@sql, ' , READ_CNT   = ', QUOTE(p_readCnt), ' ');
    END IF;
    IF p_bordSeq   IS NOT NULL AND p_bordSeq   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_SEQ   = ', QUOTE(p_bordSeq), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID    = ', QUOTE(p_sysId), '
           AND BORD_NO   = ', QUOTE(p_bordNo), '
           AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for reference.delete
DROP PROCEDURE IF EXISTS sp_reference_delete;
CREATE PROCEDURE sp_reference_delete(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for reference.updateReadCnt
DROP PROCEDURE IF EXISTS sp_reference_updateReadCnt;
CREATE PROCEDURE sp_reference_updateReadCnt(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET READ_CNT  = READ_CNT + 1
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for reference.updateDisable
DROP PROCEDURE IF EXISTS sp_reference_updateDisable;
CREATE PROCEDURE sp_reference_updateDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = NOW()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for reference.searchTarget
DROP PROCEDURE IF EXISTS sp_reference_searchTarget;
CREATE PROCEDURE sp_reference_searchTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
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
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,DATE_FORMAT(A.READ_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,DATE_FORMAT(A.CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' B.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for reference.searchTargetCount
DROP PROCEDURE IF EXISTS sp_reference_searchTargetCount;
CREATE PROCEDURE sp_reference_searchTargetCount(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for reference.selectTarget
DROP PROCEDURE IF EXISTS sp_reference_selectTarget;
CREATE PROCEDURE sp_reference_selectTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,DATE_FORMAT(A.READ_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,DATE_FORMAT(A.CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName"

              ,B.BORD_TEXT  AS "bordText"
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE A.SYS_ID      = ', QUOTE(p_sysId), '
           AND A.BORD_NO     = ', QUOTE(p_bordNo), '
           AND A.BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND A.TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');
    IF p_useFlag IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for reference.insertTarget
DROP PROCEDURE IF EXISTS sp_reference_insertTarget;
CREATE PROCEDURE sp_reference_insertTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsLang TEXT, IN p_gsUserId TEXT, IN p_item TEXT, IN p_sysId TEXT, IN p_targets TEXT)
BEGIN
    SET @sql = '';
    /* Unhandled XML content commented out */
    IF p_targets IS NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USER_ID = ', QUOTE(p_gsUserId), ' ');
    END IF;
    /* Complex nested IF block commented out:
       IF condition: targets != null
       Content: AND A.USER_ID IN
			<foreach collection="targets" item="item" open="(" close=")" separator=",">
		        #{item}
			</foreach>
    */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for reference.updateTarget
DROP PROCEDURE IF EXISTS sp_reference_updateTarget;
CREATE PROCEDURE sp_reference_updateTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD_TGT
           SET CHNG_ID     = ', QUOTE(p_gsUserId), '
             , CHNG_DATE   = NOW() ');
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_CODE = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_NAME = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' , SAVE_IDX  = ', QUOTE(p_saveIdx), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG  = ', QUOTE(p_useFlag), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID      = ', QUOTE(p_sysId), '
           AND BORD_NO     = ', QUOTE(p_bordNo), '
           AND BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for reference.updateTargetDisable
DROP PROCEDURE IF EXISTS sp_reference_updateTargetDisable;
CREATE PROCEDURE sp_reference_updateTargetDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = NOW()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for reference.deleteTargetAll
DROP PROCEDURE IF EXISTS sp_reference_deleteTargetAll;
CREATE PROCEDURE sp_reference_deleteTargetAll(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD_TGT
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for reference.updateTargetRead
DROP PROCEDURE IF EXISTS sp_reference_updateTargetRead;
CREATE PROCEDURE sp_reference_updateTargetRead(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET READ_DATE   = NOW()
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Address.search
DROP PROCEDURE IF EXISTS sp_Address_search;
CREATE PROCEDURE sp_Address_search(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_notEmpty TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_tgtUserName TEXT, IN p_tgtUserRmk TEXT, IN p_tgtVndrCode TEXT, IN p_tgtVndrName TEXT, IN p_userId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
CREATE PROCEDURE sp_Address_searchCount(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_tgtUserName TEXT, IN p_tgtUserRmk TEXT, IN p_tgtVndrCode TEXT, IN p_tgtVndrName TEXT, IN p_userId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
CREATE PROCEDURE sp_Address_insert(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_tgtUserName TEXT, IN p_tgtUserRmk TEXT, IN p_tgtVndrCode TEXT, IN p_tgtVndrName TEXT, IN p_userId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
CREATE PROCEDURE sp_Address_update(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_tgtUserName TEXT, IN p_tgtUserRmk TEXT, IN p_tgtVndrCode TEXT, IN p_tgtVndrName TEXT, IN p_userId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
CREATE PROCEDURE sp_Address_searchGroup(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_notEmpty TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtGrupName TEXT, IN p_userId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
CREATE PROCEDURE sp_Address_searchGroupCount(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtGrupName TEXT, IN p_userId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
CREATE PROCEDURE sp_Address_insertGroup(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtGrupName TEXT, IN p_tgtGrupRmk TEXT, IN p_userId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
CREATE PROCEDURE sp_Address_updateGroup(IN p_MybatisUtils TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtGrupName TEXT, IN p_tgtGrupRmk TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
CREATE PROCEDURE sp_Address_searchGroupItem(IN p_MybatisUtils TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_notEmpty TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtUserId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
CREATE PROCEDURE sp_Address_searchGroupItemCount(IN p_MybatisUtils TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtUserId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
CREATE PROCEDURE sp_Address_insertGroupItem(IN p_MybatisUtils TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtUserId TEXT, IN p_tgtUserName TEXT, IN p_tgtVndrCode TEXT, IN p_tgtVndrName TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
CREATE PROCEDURE sp_Address_updateGroupItem(IN p_MybatisUtils TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_sysId TEXT, IN p_tgtGrupId TEXT, IN p_tgtUserId TEXT, IN p_tgtUserName TEXT, IN p_tgtVndrCode TEXT, IN p_tgtVndrName TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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

-- Procedure for BoardManagement.search
DROP PROCEDURE IF EXISTS sp_BoardManagement_search;
CREATE PROCEDURE sp_BoardManagement_search(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_codeGrup TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsLang TEXT, IN p_gsSorts TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
CREATE PROCEDURE sp_BoardManagement_searchCount(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_codeGrup TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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

-- Procedure for BankSearch.search
DROP PROCEDURE IF EXISTS sp_BankSearch_search;
CREATE PROCEDURE sp_BankSearch_search(IN p_DEAL_CODE TEXT, IN p_MybatisUtils TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
	   A.DEAL_STAT
      ,A.END_DATE
      ,A.DEAL_CODE
      ,A.SHIP_TO
      ,A.DEAL_NAME
      ,A.ADDR_STR
      ,A.REPR_PERS
      ,A.ADDR_CITY
      ,A.ADDR_REGN
      ,A.POST_CODE
      ,A.TEL_NO
      ,A.FAX_NO
      ,A.E_MAIL
      ,A.CHAR_BM
      ,A.SERV_MGR
      ,A.SALE_GRUP
      ,A.LS_SIGN
      ,A.LAB_RATE
      ,A.SIGN_FORM
      ,A.CONT_MAIL_DATE
      ,A.COOP_AD_AGR
      ,A.CRE_DATE
      ,A.BRND_SOLD
      ,A.CHNG_DATE
      ,A.GE_CDF_NO
      ,A.WGO_IDX
      ,A.E_MAIL_RECV ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, '  ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM   DEAL_MAST A
        WHERE
        A.SYS_ID = ', QUOTE(p_sysId), ' ');
    IF p_DEAL_CODE   IS NOT NULL AND p_DEAL_CODE   != '' THEN
        SET @sql = CONCAT(@sql, ' AND (A.DEAL_CODE like CONCAT(''%'',', QUOTE(p_DEAL_CODE), ',''%'') OR A.DEAL_NAME like CONCAT(''%'',', QUOTE(p_DEAL_CODE), ',''%'')) ');
    END IF;
    SET @sql = CONCAT(@sql, ' ORDER BY A.DEAL_CODE ASC ');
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

-- Procedure for BankSearch.searchCount
DROP PROCEDURE IF EXISTS sp_BankSearch_searchCount;
CREATE PROCEDURE sp_BankSearch_searchCount(IN p_DEAL_CODE TEXT, IN p_MybatisUtils TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
        FROM   DEAL_MAST A
        WHERE
        A.SYS_ID = ', QUOTE(p_sysId), ' ');
    IF p_DEAL_CODE   IS NOT NULL AND p_DEAL_CODE   != '' THEN
        SET @sql = CONCAT(@sql, ' AND (A.DEAL_CODE like CONCAT(''%'',', QUOTE(p_DEAL_CODE), ',''%'') OR A.DEAL_NAME like CONCAT(''%'',', QUOTE(p_DEAL_CODE), ',''%'')) ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Video.search
DROP PROCEDURE IF EXISTS sp_Video_search;
CREATE PROCEDURE sp_Video_search(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,REGI_DATE
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,CHNG_DATE
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN ''open''
		      ELSE ''closed''
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"
		,(SELECT COUNT(BORD_PNO)
		    FROM SYS_BORD
		   WHERE SYS_ID    = A.SYS_ID
		     AND BORD_GRUP = A.BORD_GRUP
		     AND BORD_PNO  = A.BORD_NO
		)              AS "replyCnt" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_regiId    IS NOT NULL AND p_regiId    != '' THEN
        SET @sql = CONCAT(@sql, ' AND REGI_ID    = ', QUOTE(p_regiId), ' ');
    END IF;
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TITLE LIKE CONCAT(''%'', QUOTE(p_bordTitle), ''%'') ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TEXT  LIKE CONCAT(''%'', QUOTE(p_bordText), ''%'') ');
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
				AND A.BORD_TITLE LIKE '%' || #{searchText} || '%'
			</when><when test="searchKey == 'S02'">
				AND A.BORD_TEXT  LIKE '%' || #{searchText} || '%'
			</when><when test="searchKey == 'S03'">
				AND EXISTS (
				    SELECT 1
				      FROM SYS_USER
				     WHERE SYS_ID  = A.SYS_ID
				       AND USER_ID = A.REGI_ID
				       AND USER_NAME LIKE '%' || #{searchText} || '%'
				    )
			</when><otherwise>
			</otherwise></choose>
    */
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' A.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for Video.searchCount
DROP PROCEDURE IF EXISTS sp_Video_searchCount;
CREATE PROCEDURE sp_Video_searchCount(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_regiId    IS NOT NULL AND p_regiId    != '' THEN
        SET @sql = CONCAT(@sql, ' AND REGI_ID    = ', QUOTE(p_regiId), ' ');
    END IF;
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TITLE LIKE CONCAT(''%'', QUOTE(p_bordTitle), ''%'') ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TEXT  LIKE CONCAT(''%'', QUOTE(p_bordText), ''%'') ');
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
				AND A.BORD_TITLE LIKE '%' || #{searchText} || '%'
			</when><when test="searchKey == 'S02'">
				AND A.BORD_TEXT  LIKE '%' || #{searchText} || '%'
			</when><when test="searchKey == 'S03'">
				AND EXISTS (
				    SELECT 1
				      FROM SYS_USER
				     WHERE SYS_ID  = A.SYS_ID
				       AND USER_ID = A.REGI_ID
				       AND USER_NAME LIKE '%' || #{searchText} || '%'
				    )
			</when><otherwise>
			</otherwise></choose>
    */
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Video.select
DROP PROCEDURE IF EXISTS sp_Video_select;
CREATE PROCEDURE sp_Video_select(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT
         SYS_ID        AS "sysId"
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,REGI_DATE
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,CHNG_DATE
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN 'open'
		      ELSE 'closed'
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"
		,(SELECT COUNT(BORD_PNO)
		    FROM SYS_BORD
		   WHERE SYS_ID    = A.SYS_ID
		     AND BORD_GRUP = A.BORD_GRUP
		     AND BORD_PNO  = A.BORD_NO
		)              AS "replyCnt"

              ,BORD_TEXT  AS "bordText"
          FROM SYS_BORD A
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Video.insert
DROP PROCEDURE IF EXISTS sp_Video_insert;
CREATE PROCEDURE sp_Video_insert(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' INSERT
          INTO SYS_BORD
             (
           SYS_ID
         , BORD_NO
         , BORD_GRUP
         , BORD_TITLE
         , READ_CNT
         , BORD_SEQ
         , USE_FLAG
         , REGI_ID
         , REGI_DATE
         , CHNG_ID
         , CHNG_DATE ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_PNO ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT ');
    END IF;
    SET @sql = CONCAT(@sql, ' )
        VALUES
             (
           ', QUOTE(p_sysId), '
         , ', QUOTE(p_bordNo), '
         , ', QUOTE(p_bordGrup), '
         , ', QUOTE(p_bordTitle), '
         , 0
         , 999999999
         , ''Y''
         , ', QUOTE(p_gsUserId), '
         , SYSDATE()
         , ', QUOTE(p_gsUserId), '
         , SYSDATE() ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordPno), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_openType), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordText), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Video.update
DROP PROCEDURE IF EXISTS sp_Video_update;
CREATE PROCEDURE sp_Video_update(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordSeq TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_readCnt TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD
           SET
           CHNG_ID   = ', QUOTE(p_gsUserId), '
         , CHNG_DATE = SYSDATE() ');
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TITLE = ', QUOTE(p_bordTitle), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT  = ', QUOTE(p_bordText), ' ');
    END IF;
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN   = ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END   = ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_readCnt   IS NOT NULL AND p_readCnt   != '' THEN
        SET @sql = CONCAT(@sql, ' , READ_CNT   = ', QUOTE(p_readCnt), ' ');
    END IF;
    IF p_bordSeq   IS NOT NULL AND p_bordSeq   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_SEQ   = ', QUOTE(p_bordSeq), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID    = ', QUOTE(p_sysId), '
           AND BORD_NO   = ', QUOTE(p_bordNo), '
           AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Video.delete
DROP PROCEDURE IF EXISTS sp_Video_delete;
CREATE PROCEDURE sp_Video_delete(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Video.updateReadCnt
DROP PROCEDURE IF EXISTS sp_Video_updateReadCnt;
CREATE PROCEDURE sp_Video_updateReadCnt(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET READ_CNT  = READ_CNT + 1
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Video.updateDisable
DROP PROCEDURE IF EXISTS sp_Video_updateDisable;
CREATE PROCEDURE sp_Video_updateDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = SYSDATE()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for Video.searchTarget
DROP PROCEDURE IF EXISTS sp_Video_searchTarget;
CREATE PROCEDURE sp_Video_searchTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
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
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,A.READ_DATE
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,A.REGI_DATE
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,A.CHNG_DATE
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' B.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for Video.searchTargetCount
DROP PROCEDURE IF EXISTS sp_Video_searchTargetCount;
CREATE PROCEDURE sp_Video_searchTargetCount(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Video.selectTarget
DROP PROCEDURE IF EXISTS sp_Video_selectTarget;
CREATE PROCEDURE sp_Video_selectTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,A.READ_DATE
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,A.REGI_DATE
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,A.CHNG_DATE
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName"

              ,B.BORD_TEXT  AS "bordText"
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE A.SYS_ID      = ', QUOTE(p_sysId), '
           AND A.BORD_NO     = ', QUOTE(p_bordNo), '
           AND A.BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND A.TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');
    IF p_useFlag IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Video.insertTarget
DROP PROCEDURE IF EXISTS sp_Video_insertTarget;
CREATE PROCEDURE sp_Video_insertTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsLang TEXT, IN p_gsUserId TEXT, IN p_item TEXT, IN p_sysId TEXT, IN p_targets TEXT)
BEGIN
    SET @sql = '';
    /* Unhandled XML content commented out */
    IF p_targets IS NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USER_ID = ', QUOTE(p_gsUserId), ' ');
    END IF;
    /* Complex nested IF block commented out:
       IF condition: targets != null
       Content: AND A.USER_ID IN
			<foreach collection="targets" item="item" open="(" close=")" separator=",">
		        #{item}
			</foreach>
    */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Video.updateTarget
DROP PROCEDURE IF EXISTS sp_Video_updateTarget;
CREATE PROCEDURE sp_Video_updateTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD_TGT
           SET CHNG_ID     = ', QUOTE(p_gsUserId), '
             , CHNG_DATE   = SYSDATE() ');
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_CODE = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_NAME = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' , SAVE_IDX  = ', QUOTE(p_saveIdx), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG  = ', QUOTE(p_useFlag), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID      = ', QUOTE(p_sysId), '
           AND BORD_NO     = ', QUOTE(p_bordNo), '
           AND BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Video.updateTargetDisable
DROP PROCEDURE IF EXISTS sp_Video_updateTargetDisable;
CREATE PROCEDURE sp_Video_updateTargetDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = SYSDATE()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Video.deleteTargetAll
DROP PROCEDURE IF EXISTS sp_Video_deleteTargetAll;
CREATE PROCEDURE sp_Video_deleteTargetAll(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD_TGT
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for Video.updateTargetRead
DROP PROCEDURE IF EXISTS sp_Video_updateTargetRead;
CREATE PROCEDURE sp_Video_updateTargetRead(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET READ_DATE   = SYSDATE()
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Qna.search
DROP PROCEDURE IF EXISTS sp_Qna_search;
CREATE PROCEDURE sp_Qna_search(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,REGI_DATE
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,CHNG_DATE
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN ''open''
		      ELSE ''closed''
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"
		,(SELECT COUNT(BORD_PNO)
		    FROM SYS_BORD
		   WHERE SYS_ID    = A.SYS_ID
		     AND BORD_GRUP = A.BORD_GRUP
		     AND BORD_PNO  = A.BORD_NO
		)              AS "replyCnt" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_regiId    IS NOT NULL AND p_regiId    != '' THEN
        SET @sql = CONCAT(@sql, ' AND REGI_ID    = ', QUOTE(p_regiId), ' ');
    END IF;
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TITLE LIKE CONCAT(''%'', QUOTE(p_bordTitle), ''%'') ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TEXT  LIKE CONCAT(''%'', QUOTE(p_bordText), ''%'') ');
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
				AND A.BORD_TITLE LIKE '%' || #{searchText} || '%'
			</when><when test="searchKey == 'S02'">
				AND A.BORD_TEXT  LIKE '%' || #{searchText} || '%'
			</when><when test="searchKey == 'S03'">
				AND EXISTS (
				    SELECT 1
				      FROM SYS_USER
				     WHERE SYS_ID  = A.SYS_ID
				       AND USER_ID = A.REGI_ID
				       AND USER_NAME LIKE '%' || #{searchText} || '%'
				    )
			</when><otherwise>
			</otherwise></choose>
    */
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' A.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for Qna.searchCount
DROP PROCEDURE IF EXISTS sp_Qna_searchCount;
CREATE PROCEDURE sp_Qna_searchCount(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_regiId    IS NOT NULL AND p_regiId    != '' THEN
        SET @sql = CONCAT(@sql, ' AND REGI_ID    = ', QUOTE(p_regiId), ' ');
    END IF;
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TITLE LIKE CONCAT(''%'', QUOTE(p_bordTitle), ''%'') ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TEXT  LIKE CONCAT(''%'', QUOTE(p_bordText), ''%'') ');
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
				AND A.BORD_TITLE LIKE '%' || #{searchText} || '%'
			</when><when test="searchKey == 'S02'">
				AND A.BORD_TEXT  LIKE '%' || #{searchText} || '%'
			</when><when test="searchKey == 'S03'">
				AND EXISTS (
				    SELECT 1
				      FROM SYS_USER
				     WHERE SYS_ID  = A.SYS_ID
				       AND USER_ID = A.REGI_ID
				       AND USER_NAME LIKE '%' || #{searchText} || '%'
				    )
			</when><otherwise>
			</otherwise></choose>
    */
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Qna.select
DROP PROCEDURE IF EXISTS sp_Qna_select;
CREATE PROCEDURE sp_Qna_select(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT
         SYS_ID        AS "sysId"
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,REGI_DATE
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,CHNG_DATE
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN 'open'
		      ELSE 'closed'
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"
		,(SELECT COUNT(BORD_PNO)
		    FROM SYS_BORD
		   WHERE SYS_ID    = A.SYS_ID
		     AND BORD_GRUP = A.BORD_GRUP
		     AND BORD_PNO  = A.BORD_NO
		)              AS "replyCnt"

              ,BORD_TEXT  AS "bordText"
          FROM SYS_BORD A
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Qna.insert
DROP PROCEDURE IF EXISTS sp_Qna_insert;
CREATE PROCEDURE sp_Qna_insert(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' INSERT
          INTO SYS_BORD
             (
           SYS_ID
         , BORD_NO
         , BORD_GRUP
         , BORD_TITLE
         , READ_CNT
         , BORD_SEQ
         , USE_FLAG
         , REGI_ID
         , REGI_DATE
         , CHNG_ID
         , CHNG_DATE ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_PNO ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT ');
    END IF;
    SET @sql = CONCAT(@sql, ' )
        VALUES
             (
           ', QUOTE(p_sysId), '
         , ', QUOTE(p_bordNo), '
         , ', QUOTE(p_bordGrup), '
         , ', QUOTE(p_bordTitle), '
         , 0
         , 999999999
         , ''Y''
         , ', QUOTE(p_gsUserId), '
         , SYSDATE()
         , ', QUOTE(p_gsUserId), '
         , SYSDATE() ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordPno), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_openType), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordText), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Qna.update
DROP PROCEDURE IF EXISTS sp_Qna_update;
CREATE PROCEDURE sp_Qna_update(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordSeq TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_readCnt TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD
           SET
           CHNG_ID   = ', QUOTE(p_gsUserId), '
         , CHNG_DATE = SYSDATE() ');
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TITLE = ', QUOTE(p_bordTitle), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT  = ', QUOTE(p_bordText), ' ');
    END IF;
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN   = ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END   = ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_readCnt   IS NOT NULL AND p_readCnt   != '' THEN
        SET @sql = CONCAT(@sql, ' , READ_CNT   = ', QUOTE(p_readCnt), ' ');
    END IF;
    IF p_bordSeq   IS NOT NULL AND p_bordSeq   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_SEQ   = ', QUOTE(p_bordSeq), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID    = ', QUOTE(p_sysId), '
           AND BORD_NO   = ', QUOTE(p_bordNo), '
           AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Qna.delete
DROP PROCEDURE IF EXISTS sp_Qna_delete;
CREATE PROCEDURE sp_Qna_delete(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Qna.updateReadCnt
DROP PROCEDURE IF EXISTS sp_Qna_updateReadCnt;
CREATE PROCEDURE sp_Qna_updateReadCnt(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET READ_CNT  = READ_CNT + 1
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Qna.updateDisable
DROP PROCEDURE IF EXISTS sp_Qna_updateDisable;
CREATE PROCEDURE sp_Qna_updateDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = SYSDATE()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for Qna.searchTarget
DROP PROCEDURE IF EXISTS sp_Qna_searchTarget;
CREATE PROCEDURE sp_Qna_searchTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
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
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,A.READ_DATE
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,A.REGI_DATE
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,A.CHNG_DATE
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' B.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for Qna.searchTargetCount
DROP PROCEDURE IF EXISTS sp_Qna_searchTargetCount;
CREATE PROCEDURE sp_Qna_searchTargetCount(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Qna.selectTarget
DROP PROCEDURE IF EXISTS sp_Qna_selectTarget;
CREATE PROCEDURE sp_Qna_selectTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,A.READ_DATE
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,A.REGI_DATE
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,A.CHNG_DATE
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName"

              ,B.BORD_TEXT  AS "bordText"
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE A.SYS_ID      = ', QUOTE(p_sysId), '
           AND A.BORD_NO     = ', QUOTE(p_bordNo), '
           AND A.BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND A.TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');
    IF p_useFlag IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Qna.insertTarget
DROP PROCEDURE IF EXISTS sp_Qna_insertTarget;
CREATE PROCEDURE sp_Qna_insertTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsLang TEXT, IN p_gsUserId TEXT, IN p_item TEXT, IN p_sysId TEXT, IN p_targets TEXT)
BEGIN
    SET @sql = '';
    /* Unhandled XML content commented out */
    IF p_targets IS NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USER_ID = ', QUOTE(p_gsUserId), ' ');
    END IF;
    /* Complex nested IF block commented out:
       IF condition: targets != null
       Content: AND A.USER_ID IN
			<foreach collection="targets" item="item" open="(" close=")" separator=",">
		        #{item}
			</foreach>
    */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Qna.updateTarget
DROP PROCEDURE IF EXISTS sp_Qna_updateTarget;
CREATE PROCEDURE sp_Qna_updateTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD_TGT
           SET CHNG_ID     = ', QUOTE(p_gsUserId), '
             , CHNG_DATE   = SYSDATE() ');
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_CODE = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_NAME = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' , SAVE_IDX  = ', QUOTE(p_saveIdx), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG  = ', QUOTE(p_useFlag), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID      = ', QUOTE(p_sysId), '
           AND BORD_NO     = ', QUOTE(p_bordNo), '
           AND BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Qna.updateTargetDisable
DROP PROCEDURE IF EXISTS sp_Qna_updateTargetDisable;
CREATE PROCEDURE sp_Qna_updateTargetDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = SYSDATE()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Qna.deleteTargetAll
DROP PROCEDURE IF EXISTS sp_Qna_deleteTargetAll;
CREATE PROCEDURE sp_Qna_deleteTargetAll(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD_TGT
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for Qna.updateTargetRead
DROP PROCEDURE IF EXISTS sp_Qna_updateTargetRead;
CREATE PROCEDURE sp_Qna_updateTargetRead(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET READ_DATE   = SYSDATE()
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Qna.selectReplyList
DROP PROCEDURE IF EXISTS sp_Qna_selectReplyList;
CREATE PROCEDURE sp_Qna_selectReplyList(IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_sysId TEXT)
BEGIN
    SELECT
         SYS_ID        AS "sysId"
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,REGI_DATE
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,CHNG_DATE
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN 'open'
		      ELSE 'closed'
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"
		,(SELECT COUNT(BORD_PNO)
		    FROM SYS_BORD
		   WHERE SYS_ID    = A.SYS_ID
		     AND BORD_GRUP = A.BORD_GRUP
		     AND BORD_PNO  = A.BORD_NO
		)              AS "replyCnt"

              ,BORD_TEXT  AS "bordText"
	      FROM SYS_BORD A
	     WHERE A.SYS_ID    = p_sysId
	       AND A.BORD_GRUP = p_bordGrup
	       AND A.BORD_PNO  = p_bordPno
	       AND A.USE_FLAG  = "Y"
	     ORDER
	        BY A.REGI_DATE ASC;
END //

-- Procedure for Qna.selectReplyView
DROP PROCEDURE IF EXISTS sp_Qna_selectReplyView;
CREATE PROCEDURE sp_Qna_selectReplyView(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT
         SYS_ID        AS "sysId"
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,REGI_DATE
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,CHNG_DATE
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN 'open'
		      ELSE 'closed'
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"
		,(SELECT COUNT(BORD_PNO)
		    FROM SYS_BORD
		   WHERE SYS_ID    = A.SYS_ID
		     AND BORD_GRUP = A.BORD_GRUP
		     AND BORD_PNO  = A.BORD_NO
		)              AS "replyCnt"

              ,BORD_TEXT  AS "bordText"
	      FROM SYS_BORD A
	     WHERE A.SYS_ID    = p_sysId
	       AND A.BORD_GRUP = p_bordGrup
	       AND A.BORD_NO   = p_bordNo;
END //

-- Procedure for NavHelp.search
DROP PROCEDURE IF EXISTS sp_NavHelp_search;
CREATE PROCEDURE sp_NavHelp_search(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_date1 TEXT, IN p_date2 TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsOrgAuthCode TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_language TEXT, IN p_notAnyMore TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchGrp1 TEXT, IN p_searchGrp2 TEXT, IN p_searchGrp3 TEXT, IN p_searchGrp4 TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
        ,BORD_NO       AS "BORDNO1"
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "BORDTITLE1"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,FN_CONV_DATE1(BORD_BGN)
			       AS "bordBgn"
        ,FN_CONV_DATE1(BORD_END)
			       AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,OPEN_CLS	   AS "openCls"
        ,USE_FLAG      AS "useFlag"
        ,DATA_GRP1	   AS "dataGrp1"
        ,DATA_GRP2	   AS "dataGrp2"
        ,DATA_GRP3	   AS "dataGrp3"
        ,DATA_GRP4	   AS "dataGrp4"
        ,DATA_SER1	   AS "dataSer1"
        ,DATA_SER2	   AS "dataSer2"
        ,DATA_SER3	   AS "dataSer3"
        ,DATA_SER4	   AS "dataSer4"
        ,DATA_SER5	   AS "dataSer5"
        ,CONCAT(IFNULL(DATA_SER1,''''),
			IF(IFNULL(CONCAT('','',DATA_SER2),'''') = '','' OR IFNULL(CONCAT('','',DATA_SER2),'''') = '''','''',CONCAT('','',DATA_SER2)),
			IF(IFNULL(CONCAT('','',DATA_SER3),'''') = '','' OR IFNULL(CONCAT('','',DATA_SER3),'''') = '''','''',CONCAT('','',DATA_SER3)),
			IF(IFNULL(CONCAT('','',DATA_SER4),'''') = '','' OR IFNULL(CONCAT('','',DATA_SER4),'''') = '''','''',CONCAT('','',DATA_SER4)),
			IF(IFNULL(CONCAT('','',DATA_SER5),'''') = '','' OR IFNULL(CONCAT('','',DATA_SER5),'''') = '''','''',CONCAT('','',DATA_SER5)))
				   AS "dataSerT"
        ,DATA_MD01	   AS "dataMd01"
        ,DATA_MD02	   AS "dataMd02"
        ,DATA_MD03	   AS "dataMd03"
        ,DATA_MD04	   AS "dataMd04"
        ,DATA_MD05	   AS "dataMd05"
        ,DATA_MD06	   AS "dataMd06"
        ,DATA_MD07	   AS "dataMd07"
        ,DATA_MD08	   AS "dataMd08"
        ,DATA_MD09	   AS "dataMd09"
        ,DATA_MD10	   AS "dataMd10"
        ,CONCAT(IFNULL(DATA_MD01,''''),
			IF(IFNULL(CONCAT('','',DATA_MD02),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD02),'''') = '''','''',CONCAT('','',DATA_MD02)),
			IF(IFNULL(CONCAT('','',DATA_MD03),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD03),'''') = '''','''',CONCAT('','',DATA_MD03)),
			IF(IFNULL(CONCAT('','',DATA_MD04),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD04),'''') = '''','''',CONCAT('','',DATA_MD04)),
			IF(IFNULL(CONCAT('','',DATA_MD05),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD05),'''') = '''','''',CONCAT('','',DATA_MD05)),
			IF(IFNULL(CONCAT('','',DATA_MD06),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD06),'''') = '''','''',CONCAT('','',DATA_MD06)),
			IF(IFNULL(CONCAT('','',DATA_MD07),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD07),'''') = '''','''',CONCAT('','',DATA_MD07)),
			IF(IFNULL(CONCAT('','',DATA_MD08),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD08),'''') = '''','''',CONCAT('','',DATA_MD08)),
			IF(IFNULL(CONCAT('','',DATA_MD09),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD09),'''') = '''','''',CONCAT('','',DATA_MD09)),
			IF(IFNULL(CONCAT('','',DATA_MD10),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD10),'''') = '''','''',CONCAT('','',DATA_MD10)))
				   AS "dataMdT"
        ,SEAR_IDX	   AS "searIdx"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN ''open''
		      ELSE ''closed''
		 END           AS "state"
		,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"
		,(SELECT COUNT(BORD_PNO)
		    FROM SYS_BORD
		   WHERE SYS_ID    = A.SYS_ID
		     AND BORD_GRUP = A.BORD_GRUP
		     AND BORD_PNO  = A.BORD_NO
		)              AS "replyCnt"
		,CASE WHEN BORD_TYPE = ''ALL'' THEN ''All user''
		      WHEN BORD_TYPE = ''DLR'' THEN ''All dealer''
		      ELSE CONCAT(''Specific dealer :  '',(SELECT GROUP_CONCAT(TGT_USER_ID)
											    FROM SYS_BORD_TGT
											   WHERE SYS_ID    = A.SYS_ID
											     AND BORD_GRUP = A.BORD_GRUP
											     AND BORD_NO  = A.BORD_NO
											)) END           AS  "target"
		,CASE WHEN BORD_TYPE = ''ALL'' THEN ''''
		      WHEN BORD_TYPE = ''DLR'' THEN ''''
		      ELSE(SELECT GROUP_CONCAT(TGT_USER_ID)
				    FROM SYS_BORD_TGT
				   WHERE SYS_ID    = A.SYS_ID
				     AND BORD_GRUP = A.BORD_GRUP
				     AND BORD_NO  = A.BORD_NO)  END	 AS		"targetValue"
		,(SELECT FILE_NAME
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		     AND THUMB_NAIL = "Y"
		     limit 1 )              AS "thumbNail"
		,LANGUAGE ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), '
	AND USE_FLAG  = "Y" ');
    IF p_bordGrup = 'B28' THEN
        SET @sql = CONCAT(@sql, ' AND DATA_GRP2 = ''Service Bulletin'' ');
    ELSE
        SET @sql = CONCAT(@sql, '  ');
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
    /* Unhandled XML content commented out */
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    /* Unhandled XML content commented out */
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_BGN   = ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_END   = ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' AND OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    IF p_searchGrp1 IS NOT NULL AND p_searchGrp1 != '' THEN
        SET @sql = CONCAT(@sql, ' AND DATA_GRP1  = ', QUOTE(p_searchGrp1), ' ');
    END IF;
    IF p_searchGrp2 IS NOT NULL AND p_searchGrp2 != '' THEN
        SET @sql = CONCAT(@sql, ' AND DATA_GRP2  = ', QUOTE(p_searchGrp2), ' ');
    END IF;
    IF p_searchGrp3 IS NOT NULL AND p_searchGrp3 != '' THEN
        SET @sql = CONCAT(@sql, ' AND (DATA_SER1 = ', QUOTE(p_searchGrp3), ' OR DATA_SER2 = ', QUOTE(p_searchGrp3), ' OR DATA_SER3 = ', QUOTE(p_searchGrp3), ' OR DATA_SER4 = ', QUOTE(p_searchGrp3), ' OR DATA_SER5 = ', QUOTE(p_searchGrp3), ') ');
    END IF;
    IF p_searchGrp4 IS NOT NULL AND p_searchGrp4 != '' THEN
        SET @sql = CONCAT(@sql, ' AND (DATA_MD01 = ', QUOTE(p_searchGrp4), ' OR DATA_MD02 = ', QUOTE(p_searchGrp4), ' OR DATA_MD03 = ', QUOTE(p_searchGrp4), ' OR DATA_MD04 = ', QUOTE(p_searchGrp4), ' OR DATA_MD05 = ', QUOTE(p_searchGrp4), ' OR DATA_MD06 = ', QUOTE(p_searchGrp4), ' OR DATA_MD07 = ', QUOTE(p_searchGrp4), ' OR DATA_MD08 = ', QUOTE(p_searchGrp4), ' OR DATA_MD09 = ', QUOTE(p_searchGrp4), ' OR DATA_MD10 = ', QUOTE(p_searchGrp4), ') ');
    END IF;
    IF p_language IS NOT NULL AND p_language != '' THEN
        SET @sql = CONCAT(@sql, ' AND LANGUAGE = ', QUOTE(p_language), ' ');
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
			</when><when test="searchKey == 'S04'">
				AND A.SEAR_IDX  LIKE CONCAT('%',#{searchText},'%')
			</when><when test="searchKey == 'S06'">
				AND (LOWER(BORD_TITLE) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(CONVERT(BORD_TEXT USING utf8mb4)) LIKE LOWER(CONCAT('%', #{searchText}, '%'))
                    OR   LOWER(SEAR_IDX)  LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER1) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER2) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER3) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER4) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER5) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD01) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD02) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD03) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD04) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD05) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD06) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD07) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD08) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD09) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD10) LIKE LOWER(CONCAT('%',#{searchText},'%')) )
			</when><otherwise>
			</otherwise></choose>
    */
    IF p_searchKey = 'S05' THEN
        SET @sql = CONCAT(@sql, ' AND A.REGI_DATE BETWEEN FN_CONV_DATE(', QUOTE(p_date1), ') AND FN_CONV_DATE(', QUOTE(p_date2), ') ');
    ELSE
        SET @sql = CONCAT(@sql, '  ');
    END IF;
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' A.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for NavHelp.searchCount
DROP PROCEDURE IF EXISTS sp_NavHelp_searchCount;
CREATE PROCEDURE sp_NavHelp_searchCount(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_date1 TEXT, IN p_date2 TEXT, IN p_framework TEXT, IN p_gsOrgAuthCode TEXT, IN p_gsUserId TEXT, IN p_language TEXT, IN p_notAnyMore TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchGrp1 TEXT, IN p_searchGrp2 TEXT, IN p_searchGrp3 TEXT, IN p_searchGrp4 TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), '
	AND USE_FLAG  = "Y" ');
    IF p_bordGrup = 'B28' THEN
        SET @sql = CONCAT(@sql, ' AND DATA_GRP2 = ''Service Bulletin'' ');
    ELSE
        SET @sql = CONCAT(@sql, '  ');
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
    /* Unhandled XML content commented out */
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    /* Unhandled XML content commented out */
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_BGN   = ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_END   = ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' AND OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    IF p_searchGrp1 IS NOT NULL AND p_searchGrp1 != '' THEN
        SET @sql = CONCAT(@sql, ' AND DATA_GRP1  = ', QUOTE(p_searchGrp1), ' ');
    END IF;
    IF p_searchGrp2 IS NOT NULL AND p_searchGrp2 != '' THEN
        SET @sql = CONCAT(@sql, ' AND DATA_GRP2  = ', QUOTE(p_searchGrp2), ' ');
    END IF;
    IF p_searchGrp3 IS NOT NULL AND p_searchGrp3 != '' THEN
        SET @sql = CONCAT(@sql, ' AND (DATA_SER1 = ', QUOTE(p_searchGrp3), ' OR DATA_SER2 = ', QUOTE(p_searchGrp3), ' OR DATA_SER3 = ', QUOTE(p_searchGrp3), ' OR DATA_SER4 = ', QUOTE(p_searchGrp3), ' OR DATA_SER5 = ', QUOTE(p_searchGrp3), ') ');
    END IF;
    IF p_searchGrp4 IS NOT NULL AND p_searchGrp4 != '' THEN
        SET @sql = CONCAT(@sql, ' AND (DATA_MD01 = ', QUOTE(p_searchGrp4), ' OR DATA_MD02 = ', QUOTE(p_searchGrp4), ' OR DATA_MD03 = ', QUOTE(p_searchGrp4), ' OR DATA_MD04 = ', QUOTE(p_searchGrp4), ' OR DATA_MD05 = ', QUOTE(p_searchGrp4), ' OR DATA_MD06 = ', QUOTE(p_searchGrp4), ' OR DATA_MD07 = ', QUOTE(p_searchGrp4), ' OR DATA_MD08 = ', QUOTE(p_searchGrp4), ' OR DATA_MD09 = ', QUOTE(p_searchGrp4), ' OR DATA_MD10 = ', QUOTE(p_searchGrp4), ') ');
    END IF;
    IF p_language IS NOT NULL AND p_language != '' THEN
        SET @sql = CONCAT(@sql, ' AND LANGUAGE = ', QUOTE(p_language), ' ');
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
			</when><when test="searchKey == 'S04'">
				AND A.SEAR_IDX  LIKE CONCAT('%',#{searchText},'%')
			</when><when test="searchKey == 'S06'">
				AND (LOWER(BORD_TITLE) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(CONVERT(BORD_TEXT USING utf8mb4)) LIKE LOWER(CONCAT('%', #{searchText}, '%'))
                    OR   LOWER(SEAR_IDX)  LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER1) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER2) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER3) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER4) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER5) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD01) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD02) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD03) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD04) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD05) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD06) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD07) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD08) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD09) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD10) LIKE LOWER(CONCAT('%',#{searchText},'%')) )
			</when><otherwise>
			</otherwise></choose>
    */
    IF p_searchKey = 'S05' THEN
        SET @sql = CONCAT(@sql, ' AND A.REGI_DATE BETWEEN FN_CONV_DATE(', QUOTE(p_date1), ') AND FN_CONV_DATE(', QUOTE(p_date2), ') ');
    ELSE
        SET @sql = CONCAT(@sql, '  ');
    END IF;
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for NavHelp.select
DROP PROCEDURE IF EXISTS sp_NavHelp_select;
CREATE PROCEDURE sp_NavHelp_select(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT
         SYS_ID        AS "sysId"
        ,BORD_NO       AS "BORDNO1"
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "BORDTITLE1"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,FN_CONV_DATE1(BORD_BGN)
			       AS "bordBgn"
        ,FN_CONV_DATE1(BORD_END)
			       AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,OPEN_CLS	   AS "openCls"
        ,USE_FLAG      AS "useFlag"
        ,DATA_GRP1	   AS "dataGrp1"
        ,DATA_GRP2	   AS "dataGrp2"
        ,DATA_GRP3	   AS "dataGrp3"
        ,DATA_GRP4	   AS "dataGrp4"
        ,DATA_SER1	   AS "dataSer1"
        ,DATA_SER2	   AS "dataSer2"
        ,DATA_SER3	   AS "dataSer3"
        ,DATA_SER4	   AS "dataSer4"
        ,DATA_SER5	   AS "dataSer5"
        ,CONCAT(IFNULL(DATA_SER1,''),
			IF(IFNULL(CONCAT(',',DATA_SER2),'') = ',' OR IFNULL(CONCAT(',',DATA_SER2),'') = '','',CONCAT(',',DATA_SER2)),
			IF(IFNULL(CONCAT(',',DATA_SER3),'') = ',' OR IFNULL(CONCAT(',',DATA_SER3),'') = '','',CONCAT(',',DATA_SER3)),
			IF(IFNULL(CONCAT(',',DATA_SER4),'') = ',' OR IFNULL(CONCAT(',',DATA_SER4),'') = '','',CONCAT(',',DATA_SER4)),
			IF(IFNULL(CONCAT(',',DATA_SER5),'') = ',' OR IFNULL(CONCAT(',',DATA_SER5),'') = '','',CONCAT(',',DATA_SER5)))
				   AS "dataSerT"
        ,DATA_MD01	   AS "dataMd01"
        ,DATA_MD02	   AS "dataMd02"
        ,DATA_MD03	   AS "dataMd03"
        ,DATA_MD04	   AS "dataMd04"
        ,DATA_MD05	   AS "dataMd05"
        ,DATA_MD06	   AS "dataMd06"
        ,DATA_MD07	   AS "dataMd07"
        ,DATA_MD08	   AS "dataMd08"
        ,DATA_MD09	   AS "dataMd09"
        ,DATA_MD10	   AS "dataMd10"
        ,CONCAT(IFNULL(DATA_MD01,''),
			IF(IFNULL(CONCAT(',',DATA_MD02),'') = ',' OR IFNULL(CONCAT(',',DATA_MD02),'') = '','',CONCAT(',',DATA_MD02)),
			IF(IFNULL(CONCAT(',',DATA_MD03),'') = ',' OR IFNULL(CONCAT(',',DATA_MD03),'') = '','',CONCAT(',',DATA_MD03)),
			IF(IFNULL(CONCAT(',',DATA_MD04),'') = ',' OR IFNULL(CONCAT(',',DATA_MD04),'') = '','',CONCAT(',',DATA_MD04)),
			IF(IFNULL(CONCAT(',',DATA_MD05),'') = ',' OR IFNULL(CONCAT(',',DATA_MD05),'') = '','',CONCAT(',',DATA_MD05)),
			IF(IFNULL(CONCAT(',',DATA_MD06),'') = ',' OR IFNULL(CONCAT(',',DATA_MD06),'') = '','',CONCAT(',',DATA_MD06)),
			IF(IFNULL(CONCAT(',',DATA_MD07),'') = ',' OR IFNULL(CONCAT(',',DATA_MD07),'') = '','',CONCAT(',',DATA_MD07)),
			IF(IFNULL(CONCAT(',',DATA_MD08),'') = ',' OR IFNULL(CONCAT(',',DATA_MD08),'') = '','',CONCAT(',',DATA_MD08)),
			IF(IFNULL(CONCAT(',',DATA_MD09),'') = ',' OR IFNULL(CONCAT(',',DATA_MD09),'') = '','',CONCAT(',',DATA_MD09)),
			IF(IFNULL(CONCAT(',',DATA_MD10),'') = ',' OR IFNULL(CONCAT(',',DATA_MD10),'') = '','',CONCAT(',',DATA_MD10)))
				   AS "dataMdT"
        ,SEAR_IDX	   AS "searIdx"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN 'open'
		      ELSE 'closed'
		 END           AS "state"
		,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"
		,(SELECT COUNT(BORD_PNO)
		    FROM SYS_BORD
		   WHERE SYS_ID    = A.SYS_ID
		     AND BORD_GRUP = A.BORD_GRUP
		     AND BORD_PNO  = A.BORD_NO
		)              AS "replyCnt"
		,CASE WHEN BORD_TYPE = 'ALL' THEN 'All user'
		      WHEN BORD_TYPE = 'DLR' THEN 'All dealer'
		      ELSE CONCAT('Specific dealer :  ',(SELECT GROUP_CONCAT(TGT_USER_ID)
											    FROM SYS_BORD_TGT
											   WHERE SYS_ID    = A.SYS_ID
											     AND BORD_GRUP = A.BORD_GRUP
											     AND BORD_NO  = A.BORD_NO
											)) END           AS  "target"
		,CASE WHEN BORD_TYPE = 'ALL' THEN ''
		      WHEN BORD_TYPE = 'DLR' THEN ''
		      ELSE(SELECT GROUP_CONCAT(TGT_USER_ID)
				    FROM SYS_BORD_TGT
				   WHERE SYS_ID    = A.SYS_ID
				     AND BORD_GRUP = A.BORD_GRUP
				     AND BORD_NO  = A.BORD_NO)  END	 AS		"targetValue"
		,(SELECT FILE_NAME
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		     AND THUMB_NAIL = "Y"
		     limit 1 )              AS "thumbNail"
		,LANGUAGE

              ,BORD_TEXT  AS "bordText"
          FROM SYS_BORD A
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for NavHelp.insert
DROP PROCEDURE IF EXISTS sp_NavHelp_insert;
CREATE PROCEDURE sp_NavHelp_insert(IN p_LANGUAGE TEXT, IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_dataGrp1 TEXT, IN p_dataGrp2 TEXT, IN p_dataGrp3 TEXT, IN p_dataGrp4 TEXT, IN p_dataMd01 TEXT, IN p_dataMd02 TEXT, IN p_dataMd03 TEXT, IN p_dataMd04 TEXT, IN p_dataMd05 TEXT, IN p_dataMd06 TEXT, IN p_dataMd07 TEXT, IN p_dataMd08 TEXT, IN p_dataMd09 TEXT, IN p_dataMd10 TEXT, IN p_dataSer1 TEXT, IN p_dataSer2 TEXT, IN p_dataSer3 TEXT, IN p_dataSer4 TEXT, IN p_dataSer5 TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_justOne TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_searIdx TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' INSERT
          INTO SYS_BORD
             (
           SYS_ID
         , BORD_NO
         , BORD_GRUP
         , BORD_TITLE
         , READ_CNT
         , BORD_SEQ
         , USE_FLAG
         , REGI_ID
         , REGI_DATE
         , CHNG_ID
         , CHNG_DATE ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_PNO ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT ');
    END IF;
    IF p_dataGrp1  IS NOT NULL AND p_dataGrp1  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_GRP1 ');
    END IF;
    IF p_dataGrp2  IS NOT NULL AND p_dataGrp2  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_GRP2 ');
    END IF;
    IF p_dataGrp3  IS NOT NULL AND p_dataGrp3  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_GRP3 ');
    END IF;
    IF p_dataGrp4  IS NOT NULL AND p_dataGrp4  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_GRP4 ');
    END IF;
    IF p_dataSer1  IS NOT NULL AND p_dataSer1  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_SER1 ');
    END IF;
    IF p_dataSer2  IS NOT NULL AND p_dataSer2  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_SER2 ');
    END IF;
    IF p_dataSer3  IS NOT NULL AND p_dataSer3  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_SER3 ');
    END IF;
    IF p_dataSer4  IS NOT NULL AND p_dataSer4  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_SER4 ');
    END IF;
    IF p_dataSer5  IS NOT NULL AND p_dataSer5  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_SER5 ');
    END IF;
    IF p_dataMd01  IS NOT NULL AND p_dataMd01  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD01 ');
    END IF;
    IF p_dataMd02  IS NOT NULL AND p_dataMd02  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD02 ');
    END IF;
    IF p_dataMd03  IS NOT NULL AND p_dataMd03  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD03 ');
    END IF;
    IF p_dataMd04  IS NOT NULL AND p_dataMd04  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD04 ');
    END IF;
    IF p_dataMd05  IS NOT NULL AND p_dataMd05  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD05 ');
    END IF;
    IF p_dataMd06  IS NOT NULL AND p_dataMd06  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD06 ');
    END IF;
    IF p_dataMd07  IS NOT NULL AND p_dataMd07  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD07 ');
    END IF;
    IF p_dataMd08  IS NOT NULL AND p_dataMd08  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD08 ');
    END IF;
    IF p_dataMd09  IS NOT NULL AND p_dataMd09  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD09 ');
    END IF;
    IF p_dataMd10  IS NOT NULL AND p_dataMd10  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD10 ');
    END IF;
    IF p_searIdx   IS NOT NULL AND p_searIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' , SEAR_IDX ');
    END IF;
    IF p_justOne   IS NOT NULL AND p_justOne   != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_CLS ');
    END IF;
    IF p_LANGUAGE  IS NOT NULL AND p_LANGUAGE  != '' THEN
        SET @sql = CONCAT(@sql, ' , LANGUAGE ');
    END IF;
    SET @sql = CONCAT(@sql, ' )
        VALUES
             (
           ', QUOTE(p_sysId), '
         , ', QUOTE(p_bordNo), '
         , ', QUOTE(p_bordGrup), '
         , TRIM(', QUOTE(p_bordTitle), ')
         , 0
         , 999999999
         , ''Y''
         , ', QUOTE(p_gsUserId), '
         , NOW()
         , ', QUOTE(p_gsUserId), '
         , NOW() ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , FN_CONV_DATE(', QUOTE(p_bordBgn), ') ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , FN_CONV_DATE(', QUOTE(p_bordEnd), ') ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordPno), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_openType), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordText), ' ');
    END IF;
    IF p_dataGrp1  IS NOT NULL AND p_dataGrp1  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataGrp1), ' ');
    END IF;
    IF p_dataGrp2  IS NOT NULL AND p_dataGrp2  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataGrp2), ' ');
    END IF;
    IF p_dataGrp3  IS NOT NULL AND p_dataGrp3  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataGrp3), ' ');
    END IF;
    IF p_dataGrp4  IS NOT NULL AND p_dataGrp4  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataGrp4), ' ');
    END IF;
    IF p_dataSer1  IS NOT NULL AND p_dataSer1  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataSer1), ' ');
    END IF;
    IF p_dataSer2  IS NOT NULL AND p_dataSer2  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataSer2), ' ');
    END IF;
    IF p_dataSer3  IS NOT NULL AND p_dataSer3  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataSer3), ' ');
    END IF;
    IF p_dataSer4  IS NOT NULL AND p_dataSer4  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataSer4), ' ');
    END IF;
    IF p_dataSer5  IS NOT NULL AND p_dataSer5  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataSer5), ' ');
    END IF;
    IF p_dataMd01  IS NOT NULL AND p_dataMd01  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd01), ' ');
    END IF;
    IF p_dataMd02  IS NOT NULL AND p_dataMd02  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd02), ' ');
    END IF;
    IF p_dataMd03  IS NOT NULL AND p_dataMd03  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd03), ' ');
    END IF;
    IF p_dataMd04  IS NOT NULL AND p_dataMd04  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd04), ' ');
    END IF;
    IF p_dataMd05  IS NOT NULL AND p_dataMd05  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd05), ' ');
    END IF;
    IF p_dataMd06  IS NOT NULL AND p_dataMd06  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd06), ' ');
    END IF;
    IF p_dataMd07  IS NOT NULL AND p_dataMd07  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd07), ' ');
    END IF;
    IF p_dataMd08  IS NOT NULL AND p_dataMd08  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd08), ' ');
    END IF;
    IF p_dataMd09  IS NOT NULL AND p_dataMd09  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd09), ' ');
    END IF;
    IF p_dataMd10  IS NOT NULL AND p_dataMd10  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd10), ' ');
    END IF;
    IF p_searIdx   IS NOT NULL AND p_searIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_searIdx), ' ');
    END IF;
    IF p_justOne   IS NOT NULL AND p_justOne   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_justOne), ' ');
    END IF;
    IF p_LANGUAGE   IS NOT NULL AND p_LANGUAGE   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_LANGUAGE), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for NavHelp.update
DROP PROCEDURE IF EXISTS sp_NavHelp_update;
CREATE PROCEDURE sp_NavHelp_update(IN p_LANGUAGE TEXT, IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordSeq TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_dataGrp1 TEXT, IN p_dataGrp2 TEXT, IN p_dataGrp3 TEXT, IN p_dataGrp4 TEXT, IN p_dataMd01 TEXT, IN p_dataMd02 TEXT, IN p_dataMd03 TEXT, IN p_dataMd04 TEXT, IN p_dataMd05 TEXT, IN p_dataMd06 TEXT, IN p_dataMd07 TEXT, IN p_dataMd08 TEXT, IN p_dataMd09 TEXT, IN p_dataMd10 TEXT, IN p_dataSer1 TEXT, IN p_dataSer2 TEXT, IN p_dataSer3 TEXT, IN p_dataSer4 TEXT, IN p_dataSer5 TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_justOne TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_readCnt TEXT, IN p_searIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD
           SET
           CHNG_ID   = ', QUOTE(p_gsUserId), '
         , CHNG_DATE = NOW() ');
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TITLE = TRIM(', QUOTE(p_bordTitle), ') ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT  = ', QUOTE(p_bordText), ' ');
    END IF;
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN   = FN_CONV_DATE(', QUOTE(p_bordBgn), ') ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END   = FN_CONV_DATE(', QUOTE(p_bordEnd), ') ');
    END IF;
    IF p_readCnt   IS NOT NULL AND p_readCnt   != '' THEN
        SET @sql = CONCAT(@sql, ' , READ_CNT   = ', QUOTE(p_readCnt), ' ');
    END IF;
    IF p_bordSeq   IS NOT NULL AND p_bordSeq   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_SEQ   = ', QUOTE(p_bordSeq), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' , DATA_GRP1 = IFNULL(', QUOTE(p_dataGrp1), ','''')
        , DATA_GRP2 = IFNULL(', QUOTE(p_dataGrp2), ','''')
        , DATA_GRP3 = IFNULL(', QUOTE(p_dataGrp3), ','''')
        , DATA_GRP4 = IFNULL(', QUOTE(p_dataGrp4), ','''')
        , DATA_SER1 = IFNULL(', QUOTE(p_dataSer1), ','''')
        , DATA_SER2 = IFNULL(', QUOTE(p_dataSer2), ','''')
        , DATA_SER3 = IFNULL(', QUOTE(p_dataSer3), ','''')
        , DATA_SER4 = IFNULL(', QUOTE(p_dataSer4), ','''')
        , DATA_SER5 = IFNULL(', QUOTE(p_dataSer5), ','''')
        , DATA_MD01 = IFNULL(', QUOTE(p_dataMd01), ','''')
        , DATA_MD02 = IFNULL(', QUOTE(p_dataMd02), ','''')
        , DATA_MD03 = IFNULL(', QUOTE(p_dataMd03), ','''')
        , DATA_MD04 = IFNULL(', QUOTE(p_dataMd04), ','''')
        , DATA_MD05 = IFNULL(', QUOTE(p_dataMd05), ','''')
        , DATA_MD06 = IFNULL(', QUOTE(p_dataMd06), ','''')
        , DATA_MD07 = IFNULL(', QUOTE(p_dataMd07), ','''')
        , DATA_MD08 = IFNULL(', QUOTE(p_dataMd08), ','''')
        , DATA_MD09 = IFNULL(', QUOTE(p_dataMd09), ','''')
        , DATA_MD10 = IFNULL(', QUOTE(p_dataMd10), ','''')
        , SEAR_IDX  = IFNULL(', QUOTE(p_searIdx), ','''')
        , LANGUAGE  = IFNULL(', QUOTE(p_LANGUAGE), ','''') ');
    IF p_justOne  IS NOT NULL AND p_justOne  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_CLS  = ', QUOTE(p_justOne), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID    = ', QUOTE(p_sysId), '
           AND BORD_NO   = ', QUOTE(p_bordNo), '
           AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for NavHelp.delete
DROP PROCEDURE IF EXISTS sp_NavHelp_delete;
CREATE PROCEDURE sp_NavHelp_delete(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for NavHelp.updateReadCnt
DROP PROCEDURE IF EXISTS sp_NavHelp_updateReadCnt;
CREATE PROCEDURE sp_NavHelp_updateReadCnt(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET READ_CNT  = READ_CNT + 1
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for NavHelp.updateDisable
DROP PROCEDURE IF EXISTS sp_NavHelp_updateDisable;
CREATE PROCEDURE sp_NavHelp_updateDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = NOW()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for NavHelp.searchTarget
DROP PROCEDURE IF EXISTS sp_NavHelp_searchTarget;
CREATE PROCEDURE sp_NavHelp_searchTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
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
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,DATE_FORMAT(A.CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' B.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for NavHelp.searchTargetCount
DROP PROCEDURE IF EXISTS sp_NavHelp_searchTargetCount;
CREATE PROCEDURE sp_NavHelp_searchTargetCount(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for NavHelp.selectTarget
DROP PROCEDURE IF EXISTS sp_NavHelp_selectTarget;
CREATE PROCEDURE sp_NavHelp_selectTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,DATE_FORMAT(A.CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName"

              ,B.BORD_TEXT  AS "bordText"
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE A.SYS_ID      = ', QUOTE(p_sysId), '
           AND A.BORD_NO     = ', QUOTE(p_bordNo), '
           AND A.BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND A.TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');
    IF p_useFlag IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for NavHelp.insertTarget
DROP PROCEDURE IF EXISTS sp_NavHelp_insertTarget;
CREATE PROCEDURE sp_NavHelp_insertTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_item TEXT, IN p_sysId TEXT, IN p_targets TEXT)
BEGIN
    SET @sql = '';
    /* Unhandled XML content commented out */
    IF p_targets IS NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USER_ID = ', QUOTE(p_gsUserId), ' ');
    END IF;
    /* Complex nested IF block commented out:
       IF condition: targets != null
       Content: AND A.USER_ID IN
			<foreach collection="targets" item="item" open="(" close=")" separator=",">
		        #{item}
			</foreach>
    */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for NavHelp.updateTarget
DROP PROCEDURE IF EXISTS sp_NavHelp_updateTarget;
CREATE PROCEDURE sp_NavHelp_updateTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD_TGT
           SET CHNG_ID     = ', QUOTE(p_gsUserId), '
             , CHNG_DATE   = NOW() ');
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_CODE = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_NAME = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' , SAVE_IDX  = ', QUOTE(p_saveIdx), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG  = ', QUOTE(p_useFlag), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID      = ', QUOTE(p_sysId), '
           AND BORD_NO     = ', QUOTE(p_bordNo), '
           AND BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for NavHelp.updateTargetDisable
DROP PROCEDURE IF EXISTS sp_NavHelp_updateTargetDisable;
CREATE PROCEDURE sp_NavHelp_updateTargetDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = NOW()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for NavHelp.deleteTargetAll
DROP PROCEDURE IF EXISTS sp_NavHelp_deleteTargetAll;
CREATE PROCEDURE sp_NavHelp_deleteTargetAll(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD_TGT
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for NavHelp.updateTargetRead
DROP PROCEDURE IF EXISTS sp_NavHelp_updateTargetRead;
CREATE PROCEDURE sp_NavHelp_updateTargetRead(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET READ_DATE   = NOW()
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for NavHelp.searchViewsList
DROP PROCEDURE IF EXISTS sp_NavHelp_searchViewsList;
CREATE PROCEDURE sp_NavHelp_searchViewsList(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT A.TGT_USER_ID AS "tgtUserId"
	      ,A.VNDR_CODE   AS "vndrCode"
	      ,A.VNDR_NAME   AS "vndrName"
	      ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
	                     AS "readDate"
          FROM SYS_BORD_TGT A
         WHERE A.SYS_ID    = ', QUOTE(p_sysId), '
           AND A.BORD_GRUP = ', QUOTE(p_bordGrup), '
           AND A.BORD_NO   = ', QUOTE(p_bordNo), ' ');
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(searchText) and @com.wsc.framework.utils.MybatisUtils@notEmpty(searchKey)
       Content: <choose><when test="searchKey == 'S01'">
					AND (SELECT TGT_USER_ID
					           FROM SYS_BORD_TGT
					          WHERE SYS_ID      = A.SYS_ID
					            AND BORD_NO     = A.BORD_NO
					            AND TGT_USER_ID = A.TGT_USER_ID
					            AND BORD_GRUP   = A.BORD_GRUP) LIKE CONCAT('%',#{searchText},'%')
				</when><when test="searchKey == 'S02'">
					AND (SELECT VNDR_CODE
					           FROM SYS_BORD_TGT
					          WHERE SYS_ID      = A.SYS_ID
					            AND BORD_NO     = A.BORD_NO
					            AND TGT_USER_ID = A.TGT_USER_ID
					            AND BORD_GRUP   = A.BORD_GRUP) LIKE CONCAT('%',#{searchText},'%')
				</when><when test="searchKey == 'S03'">
					AND (SELECT VNDR_NAME
					           FROM SYS_BORD_TGT
					          WHERE SYS_ID      = A.SYS_ID
					            AND BORD_NO     = A.BORD_NO
					            AND TGT_USER_ID = A.TGT_USER_ID
					            AND BORD_GRUP   = A.BORD_GRUP) LIKE CONCAT('%',#{searchText},'%')
				</when><otherwise>
				</otherwise></choose>
    */
    SET @sql = CONCAT(@sql, ' ORDER
	    BY A.READ_DATE ASC, A.TGT_USER_ID ASC ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for NavHelp.searchViewsListCount
DROP PROCEDURE IF EXISTS sp_NavHelp_searchViewsListCount;
CREATE PROCEDURE sp_NavHelp_searchViewsListCount(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT COUNT(1)
          FROM SYS_BORD_ADDR A
         WHERE A.SYS_ID    = p_sysId
           AND A.BORD_GRUP = p_bordGrup
           AND A.BORD_NO   = p_bordNo;
END //

-- Procedure for NavHelp.getManualSeries
DROP PROCEDURE IF EXISTS sp_NavHelp_getManualSeries;
CREATE PROCEDURE sp_NavHelp_getManualSeries(IN p_bordGrup TEXT, IN p_sysId TEXT)
BEGIN
    SELECT A.*
	  FROM (
		SELECT DISTINCT(DATA_SER1)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_SER1 IS NOT NULL
		   AND DATA_SER1 != ''
		 UNION
		SELECT DISTINCT(DATA_SER2)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_SER2 IS NOT NULL
		   AND DATA_SER2 != ''
		 UNION
		SELECT DISTINCT(DATA_SER3)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_SER3 IS NOT NULL
		   AND DATA_SER3 != ''
		 UNION
		SELECT DISTINCT(DATA_SER4)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_SER4 IS NOT NULL
		   AND DATA_SER4 != ''
		 UNION
		SELECT DISTINCT(DATA_SER5)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_SER5 IS NOT NULL
		   AND DATA_SER5 != ''
		 UNION
		SELECT DISTINCT(CODE_CD)
		  FROM SYS_CODE
		 WHERE SYS_ID = p_sysId
		   AND CODE_GRUP = 'SERI_TYPE'
		   AND CODE_CD IS NOT NULL
		   AND CODE_CD != ''
        ) A
	ORDER BY DATA_SER1 ASC;;
END //

-- Procedure for NavHelp.getManualModel
DROP PROCEDURE IF EXISTS sp_NavHelp_getManualModel;
CREATE PROCEDURE sp_NavHelp_getManualModel(IN p_bordGrup TEXT, IN p_sysId TEXT)
BEGIN
    SELECT A.*
	  FROM   (
		SELECT DISTINCT(DATA_MD01)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD01 IS NOT NULL
		   AND DATA_MD01 != ''
		 UNION
		SELECT DISTINCT(DATA_MD02)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD02 IS NOT NULL
		   AND DATA_MD02 != ''
		 UNION
		SELECT DISTINCT(DATA_MD03)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD03 IS NOT NULL
		   AND DATA_MD03 != ''
		 UNION
		SELECT DISTINCT(DATA_MD04)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD04 IS NOT NULL
		   AND DATA_MD04 != ''
		 UNION
		SELECT DISTINCT(DATA_MD05)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD05 IS NOT NULL
		   AND DATA_MD05 != ''
		 UNION
		SELECT DISTINCT(DATA_MD06)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD06 IS NOT NULL
		   AND DATA_MD06 != ''
		 UNION
		SELECT DISTINCT(DATA_MD07)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD07 IS NOT NULL
		   AND DATA_MD07 != ''
		 UNION
		SELECT DISTINCT(DATA_MD08)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD08 IS NOT NULL
		   AND DATA_MD08 != ''
		 UNION
		SELECT DISTINCT(DATA_MD09)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD09 IS NOT NULL
		   AND DATA_MD09 != ''
		 UNION
		SELECT DISTINCT(DATA_MD10)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD10 IS NOT NULL
		   AND DATA_MD10 != ''
		 UNION
		SELECT DISTINCT(CODE_CD)
		  FROM SYS_CODE
		 WHERE SYS_ID = p_sysId
		   AND CODE_GRUP = 'MODL_CODE'
		   AND CODE_CD IS NOT NULL
		   AND CODE_CD != ''
        ) A
	ORDER BY DATA_MD01 ASC;;
END //

-- Procedure for NavHelp.getRegiUserId
DROP PROCEDURE IF EXISTS sp_NavHelp_getRegiUserId;
CREATE PROCEDURE sp_NavHelp_getRegiUserId(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT REGI_ID
		 FROM SYS_BORD
	    WHERE SYS_ID = p_sysId
	      AND BORD_GRUP =  p_bordGrup
	      AND BORD_NO = p_bordNo;
END //

-- Procedure for NavHelp.dealerCheck
DROP PROCEDURE IF EXISTS sp_NavHelp_dealerCheck;
CREATE PROCEDURE sp_NavHelp_dealerCheck(IN p_item TEXT, IN p_sysId TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(*)  AS CNT
	        FROM DEAL_MAST
	       WHERE SYS_ID  = ', QUOTE(p_sysId), '
            AND DEAL_CODE IN ');
    /* FOREACH block commented out */
    SET @sql = CONCAT(@sql, ' (NULL) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for NavHelp.selectNavHelpByMenuKey
DROP PROCEDURE IF EXISTS sp_NavHelp_selectNavHelpByMenuKey;
CREATE PROCEDURE sp_NavHelp_selectNavHelpByMenuKey(IN p_bordGrup TEXT, IN p_menuKey TEXT, IN p_sysId TEXT)
BEGIN
    SELECT
			B.BORD_NO, B.BORD_TITLE, B.BORD_TEXT, M.MENU_KEY, M.MENU_DESC,M.MENU_URL
		FROM
			SYS_MENU M
			LEFT JOIN SYS_BORD B
			ON
			B.SYS_ID = M.SYS_ID
			AND M.SYS_ID=p_sysId
			AND B.bord_grup = p_bordGrup
			AND B.BORD_NO = M.MENU_URL
		WHERE
			M.MENU_KEY = p_menuKey
		ORDER BY
			MENU_SEQ ASC
		LIMIT 1;
END //

-- Procedure for NavHelp.selectNavHelpByMenuUrl
DROP PROCEDURE IF EXISTS sp_NavHelp_selectNavHelpByMenuUrl;
CREATE PROCEDURE sp_NavHelp_selectNavHelpByMenuUrl(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    CALL sp_select_nav_help_by_menu_url(p_sysId, p_bordGrup, p_bordNo);
END //

-- Procedure for NavHelp.selectNavHelpExistsByMenuUrl
DROP PROCEDURE IF EXISTS sp_NavHelp_selectNavHelpExistsByMenuUrl;
CREATE PROCEDURE sp_NavHelp_selectNavHelpExistsByMenuUrl(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    CALL sp_select_nav_help_exists_by_menu_url(p_sysId, p_bordGrup, p_bordNo);
END //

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

-- Procedure for MyViewSearch.search
DROP PROCEDURE IF EXISTS sp_MyViewSearch_search;
CREATE PROCEDURE sp_MyViewSearch_search(IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_viewId TEXT, IN p_windId TEXT)
BEGIN
    CALL sp_get_sys_win_col(p_sysId, p_gsUserId, p_windId, p_viewId);
END //

-- Procedure for MyViewSearch.searchCount
DROP PROCEDURE IF EXISTS sp_MyViewSearch_searchCount;
CREATE PROCEDURE sp_MyViewSearch_searchCount(IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_viewId TEXT, IN p_windId TEXT)
BEGIN
    CALL sp_get_sys_win_col_count(p_sysId, p_gsUserId, p_windId, p_viewId);
END //

-- Procedure for MyViewSearch.search2
DROP PROCEDURE IF EXISTS sp_MyViewSearch_search2;
CREATE PROCEDURE sp_MyViewSearch_search2(IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_viewId TEXT, IN p_windId TEXT)
BEGIN
    CALL sp_get_user_vw_col(p_sysId, p_gsUserId, p_windId, p_viewId);
END //

-- Procedure for MyViewSearch.search2Count
DROP PROCEDURE IF EXISTS sp_MyViewSearch_search2Count;
CREATE PROCEDURE sp_MyViewSearch_search2Count(IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_viewId TEXT, IN p_windId TEXT)
BEGIN
    CALL sp_get_user_vw_col_count(p_sysId, p_gsUserId, p_windId, p_viewId);
END //

-- Procedure for MyViewSearch.getMyViewList
DROP PROCEDURE IF EXISTS sp_MyViewSearch_getMyViewList;
CREATE PROCEDURE sp_MyViewSearch_getMyViewList(IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_windId TEXT)
BEGIN
    CALL sp_get_my_view_list(p_sysId, p_gsUserId, p_windId);
END //

-- Procedure for MyViewSearch.saveMyViewMast
DROP PROCEDURE IF EXISTS sp_MyViewSearch_saveMyViewMast;
CREATE PROCEDURE sp_MyViewSearch_saveMyViewMast(IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_viewDefa TEXT, IN p_viewId TEXT, IN p_viewName TEXT, IN p_viewSeq TEXT, IN p_windId TEXT)
BEGIN
    CALL sp_save_my_view_mast(p_sysId, p_gsUserId, p_windId, p_viewId, p_viewName, p_viewSeq, p_viewDefa);
END //

-- Procedure for MyViewSearch.saveMyViewColList
DROP PROCEDURE IF EXISTS sp_MyViewSearch_saveMyViewColList;
CREATE PROCEDURE sp_MyViewSearch_saveMyViewColList(IN p_colDesc TEXT, IN p_colId TEXT, IN p_exceColId TEXT, IN p_exceDownYn TEXT, IN p_gsUserId TEXT, IN p_mergCode TEXT, IN p_style TEXT, IN p_sysId TEXT, IN p_viewId TEXT, IN p_viewSeq TEXT, IN p_viewType TEXT, IN p_windId TEXT)
BEGIN
    CALL sp_save_my_view_col(p_sysId, p_gsUserId, p_windId, p_viewId, p_colId, p_colDesc, p_viewSeq, p_viewType, p_exceColId, p_style, p_exceDownYn, p_mergCode);
END //

-- Procedure for MyViewSearch.deleteMyViewColList
DROP PROCEDURE IF EXISTS sp_MyViewSearch_deleteMyViewColList;
CREATE PROCEDURE sp_MyViewSearch_deleteMyViewColList(IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_viewId TEXT, IN p_windId TEXT)
BEGIN
    CALL sp_delete_my_view_col(p_sysId, p_gsUserId, p_windId, p_viewId);
END //

-- Procedure for MyViewSearch.getMyViewMastInfo
DROP PROCEDURE IF EXISTS sp_MyViewSearch_getMyViewMastInfo;
CREATE PROCEDURE sp_MyViewSearch_getMyViewMastInfo(IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_viewId TEXT, IN p_windId TEXT)
BEGIN
    CALL sp_get_my_view_mast(p_sysId, p_gsUserId, p_windId, p_viewId);
END //

-- Procedure for MyViewSearch.deleteMyView
DROP PROCEDURE IF EXISTS sp_MyViewSearch_deleteMyView;
CREATE PROCEDURE sp_MyViewSearch_deleteMyView(IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_viewId TEXT, IN p_windId TEXT)
BEGIN
    CALL sp_delete_my_view(p_sysId, p_gsUserId, p_windId, p_viewId);
END //

-- Procedure for bulletin.search
DROP PROCEDURE IF EXISTS sp_bulletin_search;
CREATE PROCEDURE sp_bulletin_search(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN ''open''
		      ELSE ''closed''
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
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
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' A.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for bulletin.searchCount
DROP PROCEDURE IF EXISTS sp_bulletin_searchCount;
CREATE PROCEDURE sp_bulletin_searchCount(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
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
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for bulletin.select
DROP PROCEDURE IF EXISTS sp_bulletin_select;
CREATE PROCEDURE sp_bulletin_select(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT
         SYS_ID        AS "sysId"
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN 'open'
		      ELSE 'closed'
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"

              ,BORD_TEXT  AS "bordText"
          FROM SYS_BORD A
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for bulletin.insert
DROP PROCEDURE IF EXISTS sp_bulletin_insert;
CREATE PROCEDURE sp_bulletin_insert(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' INSERT
          INTO SYS_BORD
             (
           SYS_ID
         , BORD_NO
         , BORD_GRUP
         , BORD_TITLE
         , READ_CNT
         , BORD_SEQ
         , USE_FLAG
         , REGI_ID
         , REGI_DATE
         , CHNG_ID
         , CHNG_DATE ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_PNO ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT ');
    END IF;
    SET @sql = CONCAT(@sql, ' )
        VALUES
             (
           ', QUOTE(p_sysId), '
         , ', QUOTE(p_bordNo), '
         , ', QUOTE(p_bordGrup), '
         , ', QUOTE(p_bordTitle), '
         , 0
         , 999999999
         , ''Y''
         , ', QUOTE(p_gsUserId), '
         , NOW()
         , ', QUOTE(p_gsUserId), '
         , NOW() ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordPno), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_openType), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordText), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for bulletin.update
DROP PROCEDURE IF EXISTS sp_bulletin_update;
CREATE PROCEDURE sp_bulletin_update(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordSeq TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_readCnt TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD
           SET
           CHNG_ID   = ', QUOTE(p_gsUserId), '
         , CHNG_DATE = NOW() ');
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TITLE = ', QUOTE(p_bordTitle), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT  = ', QUOTE(p_bordText), ' ');
    END IF;
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN   = ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END   = ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_readCnt   IS NOT NULL AND p_readCnt   != '' THEN
        SET @sql = CONCAT(@sql, ' , READ_CNT   = ', QUOTE(p_readCnt), ' ');
    END IF;
    IF p_bordSeq   IS NOT NULL AND p_bordSeq   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_SEQ   = ', QUOTE(p_bordSeq), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID    = ', QUOTE(p_sysId), '
           AND BORD_NO   = ', QUOTE(p_bordNo), '
           AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for bulletin.delete
DROP PROCEDURE IF EXISTS sp_bulletin_delete;
CREATE PROCEDURE sp_bulletin_delete(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for bulletin.updateReadCnt
DROP PROCEDURE IF EXISTS sp_bulletin_updateReadCnt;
CREATE PROCEDURE sp_bulletin_updateReadCnt(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET READ_CNT  = READ_CNT + 1
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for bulletin.updateDisable
DROP PROCEDURE IF EXISTS sp_bulletin_updateDisable;
CREATE PROCEDURE sp_bulletin_updateDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = NOW()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for bulletin.searchTarget
DROP PROCEDURE IF EXISTS sp_bulletin_searchTarget;
CREATE PROCEDURE sp_bulletin_searchTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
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
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,DATE_FORMAT(A.READ_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,DATE_FORMAT(A.CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' B.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for bulletin.searchTargetCount
DROP PROCEDURE IF EXISTS sp_bulletin_searchTargetCount;
CREATE PROCEDURE sp_bulletin_searchTargetCount(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for bulletin.selectTarget
DROP PROCEDURE IF EXISTS sp_bulletin_selectTarget;
CREATE PROCEDURE sp_bulletin_selectTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,DATE_FORMAT(A.READ_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,DATE_FORMAT(A.CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName"

              ,B.BORD_TEXT  AS "bordText"
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE A.SYS_ID      = ', QUOTE(p_sysId), '
           AND A.BORD_NO     = ', QUOTE(p_bordNo), '
           AND A.BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND A.TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');
    IF p_useFlag IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for bulletin.insertTarget
DROP PROCEDURE IF EXISTS sp_bulletin_insertTarget;
CREATE PROCEDURE sp_bulletin_insertTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_item TEXT, IN p_sysId TEXT, IN p_targets TEXT)
BEGIN
    SET @sql = '';
    /* Unhandled XML content commented out */
    IF p_targets IS NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USER_ID = ', QUOTE(p_gsUserId), ' ');
    END IF;
    /* Complex nested IF block commented out:
       IF condition: targets != null
       Content: AND A.USER_ID IN
			<foreach collection="targets" item="item" open="(" close=")" separator=",">
		        #{item}
			</foreach>
    */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for bulletin.updateTarget
DROP PROCEDURE IF EXISTS sp_bulletin_updateTarget;
CREATE PROCEDURE sp_bulletin_updateTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD_TGT
           SET CHNG_ID     = ', QUOTE(p_gsUserId), '
             , CHNG_DATE   = NOW() ');
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_CODE = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_NAME = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' , SAVE_IDX  = ', QUOTE(p_saveIdx), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG  = ', QUOTE(p_useFlag), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID      = ', QUOTE(p_sysId), '
           AND BORD_NO     = ', QUOTE(p_bordNo), '
           AND BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for bulletin.updateTargetDisable
DROP PROCEDURE IF EXISTS sp_bulletin_updateTargetDisable;
CREATE PROCEDURE sp_bulletin_updateTargetDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = NOW()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for bulletin.deleteTargetAll
DROP PROCEDURE IF EXISTS sp_bulletin_deleteTargetAll;
CREATE PROCEDURE sp_bulletin_deleteTargetAll(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD_TGT
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for bulletin.updateTargetRead
DROP PROCEDURE IF EXISTS sp_bulletin_updateTargetRead;
CREATE PROCEDURE sp_bulletin_updateTargetRead(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET READ_DATE   = NOW()
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Image.search
DROP PROCEDURE IF EXISTS sp_Image_search;
CREATE PROCEDURE sp_Image_search(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,REGI_DATE
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,CHNG_DATE
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN ''open''
		      ELSE ''closed''
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"
		,(SELECT COUNT(BORD_PNO)
		    FROM SYS_BORD
		   WHERE SYS_ID    = A.SYS_ID
		     AND BORD_GRUP = A.BORD_GRUP
		     AND BORD_PNO  = A.BORD_NO
		)              AS "replyCnt" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_regiId    IS NOT NULL AND p_regiId    != '' THEN
        SET @sql = CONCAT(@sql, ' AND REGI_ID    = ', QUOTE(p_regiId), ' ');
    END IF;
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TITLE LIKE CONCAT(''%'', QUOTE(p_bordTitle), ''%'') ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TEXT  LIKE CONCAT(''%'', QUOTE(p_bordText), ''%'') ');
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
				AND A.BORD_TITLE LIKE '%' || #{searchText} || '%'
			</when><when test="searchKey == 'S02'">
				AND A.BORD_TEXT  LIKE '%' || #{searchText} || '%'
			</when><when test="searchKey == 'S03'">
				AND EXISTS (
				    SELECT 1
				      FROM SYS_USER
				     WHERE SYS_ID  = A.SYS_ID
				       AND USER_ID = A.REGI_ID
				       AND USER_NAME LIKE '%' || #{searchText} || '%'
				    )
			</when><otherwise>
			</otherwise></choose>
    */
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' A.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for Image.searchCount
DROP PROCEDURE IF EXISTS sp_Image_searchCount;
CREATE PROCEDURE sp_Image_searchCount(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_regiId    IS NOT NULL AND p_regiId    != '' THEN
        SET @sql = CONCAT(@sql, ' AND REGI_ID    = ', QUOTE(p_regiId), ' ');
    END IF;
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TITLE LIKE CONCAT(''%'', QUOTE(p_bordTitle), ''%'') ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TEXT  LIKE CONCAT(''%'', QUOTE(p_bordText), ''%'') ');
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
				AND A.BORD_TITLE LIKE '%' || #{searchText} || '%'
			</when><when test="searchKey == 'S02'">
				AND A.BORD_TEXT  LIKE '%' || #{searchText} || '%'
			</when><when test="searchKey == 'S03'">
				AND EXISTS (
				    SELECT 1
				      FROM SYS_USER
				     WHERE SYS_ID  = A.SYS_ID
				       AND USER_ID = A.REGI_ID
				       AND USER_NAME LIKE '%' || #{searchText} || '%'
				    )
			</when><otherwise>
			</otherwise></choose>
    */
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Image.select
DROP PROCEDURE IF EXISTS sp_Image_select;
CREATE PROCEDURE sp_Image_select(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT
         SYS_ID        AS "sysId"
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,REGI_DATE
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,CHNG_DATE
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN 'open'
		      ELSE 'closed'
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"
		,(SELECT COUNT(BORD_PNO)
		    FROM SYS_BORD
		   WHERE SYS_ID    = A.SYS_ID
		     AND BORD_GRUP = A.BORD_GRUP
		     AND BORD_PNO  = A.BORD_NO
		)              AS "replyCnt"

              ,BORD_TEXT  AS "bordText"
          FROM SYS_BORD A
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Image.insert
DROP PROCEDURE IF EXISTS sp_Image_insert;
CREATE PROCEDURE sp_Image_insert(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' INSERT
          INTO SYS_BORD
             (
           SYS_ID
         , BORD_NO
         , BORD_GRUP
         , BORD_TITLE
         , READ_CNT
         , BORD_SEQ
         , USE_FLAG
         , REGI_ID
         , REGI_DATE
         , CHNG_ID
         , CHNG_DATE ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_PNO ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT ');
    END IF;
    SET @sql = CONCAT(@sql, ' )
        VALUES
             (
           ', QUOTE(p_sysId), '
         , ', QUOTE(p_bordNo), '
         , ', QUOTE(p_bordGrup), '
         , ', QUOTE(p_bordTitle), '
         , 0
         , 999999999
         , ''Y''
         , ', QUOTE(p_gsUserId), '
         , SYSDATE()
         , ', QUOTE(p_gsUserId), '
         , SYSDATE() ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordPno), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_openType), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordText), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Image.update
DROP PROCEDURE IF EXISTS sp_Image_update;
CREATE PROCEDURE sp_Image_update(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordSeq TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_readCnt TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD
           SET
           CHNG_ID   = ', QUOTE(p_gsUserId), '
         , CHNG_DATE = SYSDATE() ');
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TITLE = ', QUOTE(p_bordTitle), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT  = ', QUOTE(p_bordText), ' ');
    END IF;
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN   = ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END   = ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_readCnt   IS NOT NULL AND p_readCnt   != '' THEN
        SET @sql = CONCAT(@sql, ' , READ_CNT   = ', QUOTE(p_readCnt), ' ');
    END IF;
    IF p_bordSeq   IS NOT NULL AND p_bordSeq   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_SEQ   = ', QUOTE(p_bordSeq), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID    = ', QUOTE(p_sysId), '
           AND BORD_NO   = ', QUOTE(p_bordNo), '
           AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Image.delete
DROP PROCEDURE IF EXISTS sp_Image_delete;
CREATE PROCEDURE sp_Image_delete(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Image.updateReadCnt
DROP PROCEDURE IF EXISTS sp_Image_updateReadCnt;
CREATE PROCEDURE sp_Image_updateReadCnt(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET READ_CNT  = READ_CNT + 1
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Image.updateDisable
DROP PROCEDURE IF EXISTS sp_Image_updateDisable;
CREATE PROCEDURE sp_Image_updateDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = SYSDATE()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for Image.searchTarget
DROP PROCEDURE IF EXISTS sp_Image_searchTarget;
CREATE PROCEDURE sp_Image_searchTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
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
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,A.READ_DATE
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,A.REGI_DATE
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,A.CHNG_DATE
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' B.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for Image.searchTargetCount
DROP PROCEDURE IF EXISTS sp_Image_searchTargetCount;
CREATE PROCEDURE sp_Image_searchTargetCount(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Image.selectTarget
DROP PROCEDURE IF EXISTS sp_Image_selectTarget;
CREATE PROCEDURE sp_Image_selectTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,A.READ_DATE
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,A.REGI_DATE
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,A.CHNG_DATE
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName"

              ,B.BORD_TEXT  AS "bordText"
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE A.SYS_ID      = ', QUOTE(p_sysId), '
           AND A.BORD_NO     = ', QUOTE(p_bordNo), '
           AND A.BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND A.TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');
    IF p_useFlag IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Image.insertTarget
DROP PROCEDURE IF EXISTS sp_Image_insertTarget;
CREATE PROCEDURE sp_Image_insertTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsLang TEXT, IN p_gsUserId TEXT, IN p_item TEXT, IN p_sysId TEXT, IN p_targets TEXT)
BEGIN
    SET @sql = '';
    /* Unhandled XML content commented out */
    IF p_targets IS NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USER_ID = ', QUOTE(p_gsUserId), ' ');
    END IF;
    /* Complex nested IF block commented out:
       IF condition: targets != null
       Content: AND A.USER_ID IN
			<foreach collection="targets" item="item" open="(" close=")" separator=",">
		        #{item}
			</foreach>
    */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Image.updateTarget
DROP PROCEDURE IF EXISTS sp_Image_updateTarget;
CREATE PROCEDURE sp_Image_updateTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD_TGT
           SET CHNG_ID     = ', QUOTE(p_gsUserId), '
             , CHNG_DATE   = SYSDATE() ');
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_CODE = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_NAME = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' , SAVE_IDX  = ', QUOTE(p_saveIdx), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG  = ', QUOTE(p_useFlag), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID      = ', QUOTE(p_sysId), '
           AND BORD_NO     = ', QUOTE(p_bordNo), '
           AND BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Image.updateTargetDisable
DROP PROCEDURE IF EXISTS sp_Image_updateTargetDisable;
CREATE PROCEDURE sp_Image_updateTargetDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = SYSDATE()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Image.deleteTargetAll
DROP PROCEDURE IF EXISTS sp_Image_deleteTargetAll;
CREATE PROCEDURE sp_Image_deleteTargetAll(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD_TGT
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for Image.updateTargetRead
DROP PROCEDURE IF EXISTS sp_Image_updateTargetRead;
CREATE PROCEDURE sp_Image_updateTargetRead(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET READ_DATE   = SYSDATE()
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Help.search
DROP PROCEDURE IF EXISTS sp_Help_search;
CREATE PROCEDURE sp_Help_search(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsLang TEXT, IN p_gsSorts TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,( SELECT MENU_DESC
			 FROM SYS_MENU
		    WHERE SYS_ID = ', QUOTE(p_sysId), '
			  AND MENU_KEY = BORD_TITLE  )   AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_HELP
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP
		               AND SYS_LANG = ', QUOTE(p_gsLang), ') = 0
		      THEN ''open''
		      ELSE ''closed''
		 END           AS "state" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_HELP A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), '
	AND SYS_LANG  = ', QUOTE(p_gsLang), ' ');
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
				AND A.BORD_TITLE LIKE CONCAT('%', #{searchText},'%')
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
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' A.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for Help.searchCount
DROP PROCEDURE IF EXISTS sp_Help_searchCount;
CREATE PROCEDURE sp_Help_searchCount(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsLang TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_HELP A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), '
	AND SYS_LANG  = ', QUOTE(p_gsLang), ' ');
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
				AND A.BORD_TITLE LIKE CONCAT('%', #{searchText},'%')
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
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Help.select
DROP PROCEDURE IF EXISTS sp_Help_select;
CREATE PROCEDURE sp_Help_select(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsLang TEXT, IN p_menukey TEXT, IN p_notEmpty TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT
         SYS_ID        AS "sysId"
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE   AS "bordTitle"
        ,( SELECT MENU_DESC
			 FROM SYS_MENU
		    WHERE SYS_ID = ', QUOTE(p_sysId), '
			  AND MENU_KEY = BORD_TITLE  )   AS "bordTitle2"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_HELP
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP
		               AND SYS_LANG = ', QUOTE(p_gsLang), ') = 0
		      THEN ''open''
		      ELSE ''closed''
		 END           AS "state"

              ,BORD_TEXT  AS "bordText"
          FROM SYS_HELP A
         WHERE SYS_ID    = ', QUOTE(p_sysId), '
           AND BORD_GRUP = ', QUOTE(p_bordGrup), '
           AND SYS_LANG = ', QUOTE(p_gsLang), ' ');
    IF p_menukey IS NOT NULL AND p_menukey != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = (SELECT BORD_NO FROM SYS_HELP WHERE SYS_ID = ', QUOTE(p_sysId), ' AND SYS_LANG = ', QUOTE(p_gsLang), '  AND BORD_GRUP = ', QUOTE(p_bordGrup), '  AND BORD_TITLE = ', QUOTE(p_menukey), ' AND BORD_TYPE= ', QUOTE(p_bordType), ' ) ');
    ELSE
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Help.insert
DROP PROCEDURE IF EXISTS sp_Help_insert;
CREATE PROCEDURE sp_Help_insert(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsLang TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' INSERT
          INTO SYS_HELP
             (
           SYS_ID
         , BORD_NO
         , BORD_GRUP
         , BORD_TITLE
         , READ_CNT
         , BORD_SEQ
         , USE_FLAG
         , REGI_ID
         , REGI_DATE
         , CHNG_ID
         , CHNG_DATE
         , SYS_LANG ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_PNO ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT ');
    END IF;
    SET @sql = CONCAT(@sql, ' )
        VALUES
             (
           ', QUOTE(p_sysId), '
         , ', QUOTE(p_bordNo), '
         , ', QUOTE(p_bordGrup), '
         , ', QUOTE(p_bordTitle), '
         , 0
         , 999999999
         , ''Y''
         , ', QUOTE(p_gsUserId), '
         , NOW()
         , ', QUOTE(p_gsUserId), '
         , NOW()
         , ', QUOTE(p_gsLang), ' ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordPno), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_openType), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordText), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Help.update
DROP PROCEDURE IF EXISTS sp_Help_update;
CREATE PROCEDURE sp_Help_update(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordSeq TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsLang TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_readCnt TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_HELP
           SET
           CHNG_ID   = ', QUOTE(p_gsUserId), '
         , CHNG_DATE = NOW() ');
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TITLE = ', QUOTE(p_bordTitle), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT  = ', QUOTE(p_bordText), ' ');
    END IF;
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN   = ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END   = ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_readCnt   IS NOT NULL AND p_readCnt   != '' THEN
        SET @sql = CONCAT(@sql, ' , READ_CNT   = ', QUOTE(p_readCnt), ' ');
    END IF;
    IF p_bordSeq   IS NOT NULL AND p_bordSeq   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_SEQ   = ', QUOTE(p_bordSeq), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID    = ', QUOTE(p_sysId), '
           AND BORD_NO   = ', QUOTE(p_bordNo), '
           AND BORD_GRUP = ', QUOTE(p_bordGrup), '
           AND SYS_LANG = ', QUOTE(p_gsLang), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Help.delete
DROP PROCEDURE IF EXISTS sp_Help_delete;
CREATE PROCEDURE sp_Help_delete(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsLang TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_HELP
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup
           AND SYS_LANG = p_gsLang;
END //

-- Procedure for Help.updateReadCnt
DROP PROCEDURE IF EXISTS sp_Help_updateReadCnt;
CREATE PROCEDURE sp_Help_updateReadCnt(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsLang TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_HELP
           SET READ_CNT  = READ_CNT + 1
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup
           AND SYS_LANG = p_gsLang;
END //

-- Procedure for Help.updateDisable
DROP PROCEDURE IF EXISTS sp_Help_updateDisable;
CREATE PROCEDURE sp_Help_updateDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsLang TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_HELP
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = NOW()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND SYS_LANG = p_gsLang;
END //

-- Procedure for Help.searchTarget
DROP PROCEDURE IF EXISTS sp_Help_searchTarget;
CREATE PROCEDURE sp_Help_searchTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsLang TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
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
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,DATE_FORMAT(A.READ_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,DATE_FORMAT(A.CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "chngDate"
        ,BORD_TITLE  AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_HELP      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
	       AND SYS_LANG = ', QUOTE(p_gsLang), '
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' B.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for Help.searchTargetCount
DROP PROCEDURE IF EXISTS sp_Help_searchTargetCount;
CREATE PROCEDURE sp_Help_searchTargetCount(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsLang TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_HELP      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
	       AND SYS_LANG = ', QUOTE(p_gsLang), '
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Help.selectTarget
DROP PROCEDURE IF EXISTS sp_Help_selectTarget;
CREATE PROCEDURE sp_Help_selectTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsLang TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,DATE_FORMAT(A.READ_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,DATE_FORMAT(A.CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "chngDate"
        ,BORD_TITLE  AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName"

              ,B.BORD_TEXT  AS "bordText"
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_HELP      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
	       AND SYS_LANG = ', QUOTE(p_gsLang), '
         WHERE A.SYS_ID      = ', QUOTE(p_sysId), '
           AND A.BORD_NO     = ', QUOTE(p_bordNo), '
           AND A.BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND A.TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');
    IF p_useFlag IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Help.insertTarget
DROP PROCEDURE IF EXISTS sp_Help_insertTarget;
CREATE PROCEDURE sp_Help_insertTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsLang TEXT, IN p_gsUserId TEXT, IN p_item TEXT, IN p_sysId TEXT, IN p_targets TEXT)
BEGIN
    SET @sql = '';
    /* Unhandled XML content commented out */
    IF p_targets IS NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USER_ID = ', QUOTE(p_gsUserId), ' ');
    END IF;
    /* Complex nested IF block commented out:
       IF condition: targets != null
       Content: AND A.USER_ID IN
			<foreach collection="targets" item="item" open="(" close=")" separator=",">
		        #{item}
			</foreach>
    */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Help.updateTarget
DROP PROCEDURE IF EXISTS sp_Help_updateTarget;
CREATE PROCEDURE sp_Help_updateTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD_TGT
           SET CHNG_ID     = ', QUOTE(p_gsUserId), '
             , CHNG_DATE   = NOW() ');
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_CODE = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_NAME = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' , SAVE_IDX  = ', QUOTE(p_saveIdx), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG  = ', QUOTE(p_useFlag), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID      = ', QUOTE(p_sysId), '
           AND BORD_NO     = ', QUOTE(p_bordNo), '
           AND BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Help.updateTargetDisable
DROP PROCEDURE IF EXISTS sp_Help_updateTargetDisable;
CREATE PROCEDURE sp_Help_updateTargetDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = NOW()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Help.deleteTargetAll
DROP PROCEDURE IF EXISTS sp_Help_deleteTargetAll;
CREATE PROCEDURE sp_Help_deleteTargetAll(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD_TGT
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for Help.updateTargetRead
DROP PROCEDURE IF EXISTS sp_Help_updateTargetRead;
CREATE PROCEDURE sp_Help_updateTargetRead(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET READ_DATE   = NOW()
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Help.getMenuList
DROP PROCEDURE IF EXISTS sp_Help_getMenuList;
CREATE PROCEDURE sp_Help_getMenuList(IN p_sysId TEXT)
BEGIN
    SELECT SYS_ID
		     , MENU_KEY
		     , MENU_DESC
		  FROM SYS_MENU
		 WHERE SYS_ID = p_sysId
		   AND MENU_URL != '#'
		 ORDER BY MENU_KEY ASC;
END //

-- Procedure for Help.getInsertChk
DROP PROCEDURE IF EXISTS sp_Help_getInsertChk;
CREATE PROCEDURE sp_Help_getInsertChk(IN p_bordGrup TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_gsLang TEXT, IN p_sysId TEXT)
BEGIN
    SELECT COUNT(1) AS CNT
		  FROM SYS_HELP
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND BORD_TITLE = p_bordTitle
		   AND BORD_TYPE=p_bordType
		   AND SYS_LANG = p_gsLang;
END //

-- Procedure for Help.getHelpList
DROP PROCEDURE IF EXISTS sp_Help_getHelpList;
CREATE PROCEDURE sp_Help_getHelpList(IN p_emenukey TEXT, IN p_gsLang TEXT, IN p_sysId TEXT)
BEGIN
    SELECT SYS_ID        AS "sysId"
		     , BORD_NO       AS "bordNo"
		     , BORD_GRUP     AS "bordGrup"
		     , BORD_TITLE   AS "bordTitle"
		     , (SELECT MENU_DESC
					    FROM SYS_MENU
				     WHERE SYS_ID = p_sysId
					    AND MENU_KEY = BORD_TITLE  )   AS "bordTitle2"
		     , BORD_TYPE     AS "bordType"
		     , BORD_BGN      AS "bordBgn"
		     , BORD_END      AS "bordEnd"
		     , READ_CNT      AS "readCnt"
		     , BORD_SEQ      AS "bordSeq"
		     , BORD_PNO      AS "bordPno"
		     , OPEN_TYPE     AS "openType"
		     , USE_FLAG      AS "useFlag"
		     , REGI_ID       AS "regiId"
		     , DATE_FORMAT(REGI_DATE,'%Y-%m-%d %H:%i:%s')  AS "regiDate"
		     , CHNG_ID       AS "chngId"
		     , DATE_FORMAT(CHNG_DATE,'%Y-%m-%d %H:%i:%s')  AS "chngDate"
			 ,(SELECT USER_NAME
			     FROM SYS_USER
			    WHERE SYS_ID  = A.SYS_ID
			      AND USER_ID = A.REGI_ID
			  )             AS "regiName"
			 ,(SELECT USER_NAME
			     FROM SYS_USER
			    WHERE SYS_ID  = A.SYS_ID
			      AND USER_ID = A.CHNG_ID
			  )             AS "chngName"
			 , BORD_TEXT  AS "bordText"
		     , 'HELPVIEW' as "gubun"
		  FROM SYS_HELP A
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = 'B10'
		   AND BORD_TYPE= 'HEP'
		   AND SYS_LANG = p_gsLang
		   AND A.BORD_NO     = (SELECT BORD_NO FROM SYS_HELP WHERE SYS_ID = p_sysId AND SYS_LANG = p_gsLang  AND BORD_GRUP = 'B10'  AND BORD_TITLE = p_emenukey AND BORD_TYPE= 'HEP' );
END //

-- Procedure for Board.search
DROP PROCEDURE IF EXISTS sp_Board_search;
CREATE PROCEDURE sp_Board_search(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_date1 TEXT, IN p_date2 TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsOrgAuthCode TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_language TEXT, IN p_notAnyMore TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchGrp1 TEXT, IN p_searchGrp2 TEXT, IN p_searchGrp3 TEXT, IN p_searchGrp4 TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
        ,BORD_NO       AS "BORDNO1"
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "BORDTITLE1"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,FN_CONV_DATE1(BORD_BGN)
			       AS "bordBgn"
        ,FN_CONV_DATE1(BORD_END)
			       AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,OPEN_CLS	   AS "openCls"
        ,USE_FLAG      AS "useFlag"
        ,DATA_GRP1	   AS "dataGrp1"
        ,DATA_GRP2	   AS "dataGrp2"
        ,DATA_GRP3	   AS "dataGrp3"
        ,DATA_GRP4	   AS "dataGrp4"
        ,DATA_SER1	   AS "dataSer1"
        ,DATA_SER2	   AS "dataSer2"
        ,DATA_SER3	   AS "dataSer3"
        ,DATA_SER4	   AS "dataSer4"
        ,DATA_SER5	   AS "dataSer5"
        ,CONCAT(IFNULL(DATA_SER1,''''),
			IF(IFNULL(CONCAT('','',DATA_SER2),'''') = '','' OR IFNULL(CONCAT('','',DATA_SER2),'''') = '''','''',CONCAT('','',DATA_SER2)),
			IF(IFNULL(CONCAT('','',DATA_SER3),'''') = '','' OR IFNULL(CONCAT('','',DATA_SER3),'''') = '''','''',CONCAT('','',DATA_SER3)),
			IF(IFNULL(CONCAT('','',DATA_SER4),'''') = '','' OR IFNULL(CONCAT('','',DATA_SER4),'''') = '''','''',CONCAT('','',DATA_SER4)),
			IF(IFNULL(CONCAT('','',DATA_SER5),'''') = '','' OR IFNULL(CONCAT('','',DATA_SER5),'''') = '''','''',CONCAT('','',DATA_SER5)))
				   AS "dataSerT"
        ,DATA_MD01	   AS "dataMd01"
        ,DATA_MD02	   AS "dataMd02"
        ,DATA_MD03	   AS "dataMd03"
        ,DATA_MD04	   AS "dataMd04"
        ,DATA_MD05	   AS "dataMd05"
        ,DATA_MD06	   AS "dataMd06"
        ,DATA_MD07	   AS "dataMd07"
        ,DATA_MD08	   AS "dataMd08"
        ,DATA_MD09	   AS "dataMd09"
        ,DATA_MD10	   AS "dataMd10"
        ,CONCAT(IFNULL(DATA_MD01,''''),
			IF(IFNULL(CONCAT('','',DATA_MD02),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD02),'''') = '''','''',CONCAT('','',DATA_MD02)),
			IF(IFNULL(CONCAT('','',DATA_MD03),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD03),'''') = '''','''',CONCAT('','',DATA_MD03)),
			IF(IFNULL(CONCAT('','',DATA_MD04),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD04),'''') = '''','''',CONCAT('','',DATA_MD04)),
			IF(IFNULL(CONCAT('','',DATA_MD05),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD05),'''') = '''','''',CONCAT('','',DATA_MD05)),
			IF(IFNULL(CONCAT('','',DATA_MD06),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD06),'''') = '''','''',CONCAT('','',DATA_MD06)),
			IF(IFNULL(CONCAT('','',DATA_MD07),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD07),'''') = '''','''',CONCAT('','',DATA_MD07)),
			IF(IFNULL(CONCAT('','',DATA_MD08),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD08),'''') = '''','''',CONCAT('','',DATA_MD08)),
			IF(IFNULL(CONCAT('','',DATA_MD09),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD09),'''') = '''','''',CONCAT('','',DATA_MD09)),
			IF(IFNULL(CONCAT('','',DATA_MD10),'''') = '','' OR IFNULL(CONCAT('','',DATA_MD10),'''') = '''','''',CONCAT('','',DATA_MD10)))
				   AS "dataMdT"
        ,SEAR_IDX	   AS "searIdx"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN ''open''
		      ELSE ''closed''
		 END           AS "state"
		,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"
		,(SELECT COUNT(BORD_PNO)
		    FROM SYS_BORD
		   WHERE SYS_ID    = A.SYS_ID
		     AND BORD_GRUP = A.BORD_GRUP
		     AND BORD_PNO  = A.BORD_NO
		)              AS "replyCnt"
		,CASE WHEN BORD_TYPE = ''ALL'' THEN ''All user''
		      WHEN BORD_TYPE = ''DLR'' THEN ''All dealer''
		      ELSE CONCAT(''Specific dealer :  '',(SELECT GROUP_CONCAT(TGT_USER_ID)
											    FROM SYS_BORD_TGT
											   WHERE SYS_ID    = A.SYS_ID
											     AND BORD_GRUP = A.BORD_GRUP
											     AND BORD_NO  = A.BORD_NO
											)) END           AS  "target"
		,CASE WHEN BORD_TYPE = ''ALL'' THEN ''''
		      WHEN BORD_TYPE = ''DLR'' THEN ''''
		      ELSE(SELECT GROUP_CONCAT(TGT_USER_ID)
				    FROM SYS_BORD_TGT
				   WHERE SYS_ID    = A.SYS_ID
				     AND BORD_GRUP = A.BORD_GRUP
				     AND BORD_NO  = A.BORD_NO)  END	 AS		"targetValue"
		,(SELECT FILE_NAME
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		     AND THUMB_NAIL = "Y"
		     limit 1 )              AS "thumbNail"
		,LANGUAGE ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), '
	AND USE_FLAG  = "Y" ');
    IF p_bordGrup = 'B28' THEN
        SET @sql = CONCAT(@sql, ' AND DATA_GRP2 = ''Service Bulletin'' ');
    ELSE
        SET @sql = CONCAT(@sql, '  ');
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
    /* Unhandled XML content commented out */
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    /* Unhandled XML content commented out */
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_BGN   = ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_END   = ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' AND OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    IF p_searchGrp1 IS NOT NULL AND p_searchGrp1 != '' THEN
        SET @sql = CONCAT(@sql, ' AND DATA_GRP1  = ', QUOTE(p_searchGrp1), ' ');
    END IF;
    IF p_searchGrp2 IS NOT NULL AND p_searchGrp2 != '' THEN
        SET @sql = CONCAT(@sql, ' AND DATA_GRP2  = ', QUOTE(p_searchGrp2), ' ');
    END IF;
    IF p_searchGrp3 IS NOT NULL AND p_searchGrp3 != '' THEN
        SET @sql = CONCAT(@sql, ' AND (DATA_SER1 = ', QUOTE(p_searchGrp3), ' OR DATA_SER2 = ', QUOTE(p_searchGrp3), ' OR DATA_SER3 = ', QUOTE(p_searchGrp3), ' OR DATA_SER4 = ', QUOTE(p_searchGrp3), ' OR DATA_SER5 = ', QUOTE(p_searchGrp3), ') ');
    END IF;
    IF p_searchGrp4 IS NOT NULL AND p_searchGrp4 != '' THEN
        SET @sql = CONCAT(@sql, ' AND (DATA_MD01 = ', QUOTE(p_searchGrp4), ' OR DATA_MD02 = ', QUOTE(p_searchGrp4), ' OR DATA_MD03 = ', QUOTE(p_searchGrp4), ' OR DATA_MD04 = ', QUOTE(p_searchGrp4), ' OR DATA_MD05 = ', QUOTE(p_searchGrp4), ' OR DATA_MD06 = ', QUOTE(p_searchGrp4), ' OR DATA_MD07 = ', QUOTE(p_searchGrp4), ' OR DATA_MD08 = ', QUOTE(p_searchGrp4), ' OR DATA_MD09 = ', QUOTE(p_searchGrp4), ' OR DATA_MD10 = ', QUOTE(p_searchGrp4), ') ');
    END IF;
    IF p_language IS NOT NULL AND p_language != '' THEN
        SET @sql = CONCAT(@sql, ' AND LANGUAGE = ', QUOTE(p_language), ' ');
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
			</when><when test="searchKey == 'S04'">
				AND A.SEAR_IDX  LIKE CONCAT('%',#{searchText},'%')
			</when><when test="searchKey == 'S06'">
				AND (LOWER(BORD_TITLE) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(CONVERT(BORD_TEXT USING utf8mb4)) LIKE LOWER(CONCAT('%', #{searchText}, '%'))
                    OR   LOWER(SEAR_IDX)  LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER1) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER2) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER3) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER4) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER5) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD01) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD02) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD03) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD04) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD05) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD06) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD07) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD08) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD09) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD10) LIKE LOWER(CONCAT('%',#{searchText},'%')) )
			</when><otherwise>
			</otherwise></choose>
    */
    IF p_searchKey = 'S05' THEN
        SET @sql = CONCAT(@sql, ' AND A.REGI_DATE BETWEEN FN_CONV_DATE(', QUOTE(p_date1), ') AND FN_CONV_DATE(', QUOTE(p_date2), ') ');
    ELSE
        SET @sql = CONCAT(@sql, '  ');
    END IF;
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' A.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for Board.searchCount
DROP PROCEDURE IF EXISTS sp_Board_searchCount;
CREATE PROCEDURE sp_Board_searchCount(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_date1 TEXT, IN p_date2 TEXT, IN p_framework TEXT, IN p_gsOrgAuthCode TEXT, IN p_gsUserId TEXT, IN p_language TEXT, IN p_notAnyMore TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchGrp1 TEXT, IN p_searchGrp2 TEXT, IN p_searchGrp3 TEXT, IN p_searchGrp4 TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), '
	AND USE_FLAG  = "Y" ');
    IF p_bordGrup = 'B28' THEN
        SET @sql = CONCAT(@sql, ' AND DATA_GRP2 = ''Service Bulletin'' ');
    ELSE
        SET @sql = CONCAT(@sql, '  ');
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
    /* Unhandled XML content commented out */
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    /* Unhandled XML content commented out */
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_BGN   = ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_END   = ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' AND OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    IF p_searchGrp1 IS NOT NULL AND p_searchGrp1 != '' THEN
        SET @sql = CONCAT(@sql, ' AND DATA_GRP1  = ', QUOTE(p_searchGrp1), ' ');
    END IF;
    IF p_searchGrp2 IS NOT NULL AND p_searchGrp2 != '' THEN
        SET @sql = CONCAT(@sql, ' AND DATA_GRP2  = ', QUOTE(p_searchGrp2), ' ');
    END IF;
    IF p_searchGrp3 IS NOT NULL AND p_searchGrp3 != '' THEN
        SET @sql = CONCAT(@sql, ' AND (DATA_SER1 = ', QUOTE(p_searchGrp3), ' OR DATA_SER2 = ', QUOTE(p_searchGrp3), ' OR DATA_SER3 = ', QUOTE(p_searchGrp3), ' OR DATA_SER4 = ', QUOTE(p_searchGrp3), ' OR DATA_SER5 = ', QUOTE(p_searchGrp3), ') ');
    END IF;
    IF p_searchGrp4 IS NOT NULL AND p_searchGrp4 != '' THEN
        SET @sql = CONCAT(@sql, ' AND (DATA_MD01 = ', QUOTE(p_searchGrp4), ' OR DATA_MD02 = ', QUOTE(p_searchGrp4), ' OR DATA_MD03 = ', QUOTE(p_searchGrp4), ' OR DATA_MD04 = ', QUOTE(p_searchGrp4), ' OR DATA_MD05 = ', QUOTE(p_searchGrp4), ' OR DATA_MD06 = ', QUOTE(p_searchGrp4), ' OR DATA_MD07 = ', QUOTE(p_searchGrp4), ' OR DATA_MD08 = ', QUOTE(p_searchGrp4), ' OR DATA_MD09 = ', QUOTE(p_searchGrp4), ' OR DATA_MD10 = ', QUOTE(p_searchGrp4), ') ');
    END IF;
    IF p_language IS NOT NULL AND p_language != '' THEN
        SET @sql = CONCAT(@sql, ' AND LANGUAGE = ', QUOTE(p_language), ' ');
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
			</when><when test="searchKey == 'S04'">
				AND A.SEAR_IDX  LIKE CONCAT('%',#{searchText},'%')
			</when><when test="searchKey == 'S06'">
				AND (LOWER(BORD_TITLE) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(CONVERT(BORD_TEXT USING utf8mb4)) LIKE LOWER(CONCAT('%', #{searchText}, '%'))
                    OR   LOWER(SEAR_IDX)  LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER1) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER2) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER3) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER4) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_SER5) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD01) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD02) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD03) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD04) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD05) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD06) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD07) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD08) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD09) LIKE LOWER(CONCAT('%',#{searchText},'%'))
                    OR   LOWER(DATA_MD10) LIKE LOWER(CONCAT('%',#{searchText},'%')) )
			</when><otherwise>
			</otherwise></choose>
    */
    IF p_searchKey = 'S05' THEN
        SET @sql = CONCAT(@sql, ' AND A.REGI_DATE BETWEEN FN_CONV_DATE(', QUOTE(p_date1), ') AND FN_CONV_DATE(', QUOTE(p_date2), ') ');
    ELSE
        SET @sql = CONCAT(@sql, '  ');
    END IF;
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Board.select
DROP PROCEDURE IF EXISTS sp_Board_select;
CREATE PROCEDURE sp_Board_select(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT
         SYS_ID        AS "sysId"
        ,BORD_NO       AS "BORDNO1"
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "BORDTITLE1"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,FN_CONV_DATE1(BORD_BGN)
			       AS "bordBgn"
        ,FN_CONV_DATE1(BORD_END)
			       AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,OPEN_CLS	   AS "openCls"
        ,USE_FLAG      AS "useFlag"
        ,DATA_GRP1	   AS "dataGrp1"
        ,DATA_GRP2	   AS "dataGrp2"
        ,DATA_GRP3	   AS "dataGrp3"
        ,DATA_GRP4	   AS "dataGrp4"
        ,DATA_SER1	   AS "dataSer1"
        ,DATA_SER2	   AS "dataSer2"
        ,DATA_SER3	   AS "dataSer3"
        ,DATA_SER4	   AS "dataSer4"
        ,DATA_SER5	   AS "dataSer5"
        ,CONCAT(IFNULL(DATA_SER1,''),
			IF(IFNULL(CONCAT(',',DATA_SER2),'') = ',' OR IFNULL(CONCAT(',',DATA_SER2),'') = '','',CONCAT(',',DATA_SER2)),
			IF(IFNULL(CONCAT(',',DATA_SER3),'') = ',' OR IFNULL(CONCAT(',',DATA_SER3),'') = '','',CONCAT(',',DATA_SER3)),
			IF(IFNULL(CONCAT(',',DATA_SER4),'') = ',' OR IFNULL(CONCAT(',',DATA_SER4),'') = '','',CONCAT(',',DATA_SER4)),
			IF(IFNULL(CONCAT(',',DATA_SER5),'') = ',' OR IFNULL(CONCAT(',',DATA_SER5),'') = '','',CONCAT(',',DATA_SER5)))
				   AS "dataSerT"
        ,DATA_MD01	   AS "dataMd01"
        ,DATA_MD02	   AS "dataMd02"
        ,DATA_MD03	   AS "dataMd03"
        ,DATA_MD04	   AS "dataMd04"
        ,DATA_MD05	   AS "dataMd05"
        ,DATA_MD06	   AS "dataMd06"
        ,DATA_MD07	   AS "dataMd07"
        ,DATA_MD08	   AS "dataMd08"
        ,DATA_MD09	   AS "dataMd09"
        ,DATA_MD10	   AS "dataMd10"
        ,CONCAT(IFNULL(DATA_MD01,''),
			IF(IFNULL(CONCAT(',',DATA_MD02),'') = ',' OR IFNULL(CONCAT(',',DATA_MD02),'') = '','',CONCAT(',',DATA_MD02)),
			IF(IFNULL(CONCAT(',',DATA_MD03),'') = ',' OR IFNULL(CONCAT(',',DATA_MD03),'') = '','',CONCAT(',',DATA_MD03)),
			IF(IFNULL(CONCAT(',',DATA_MD04),'') = ',' OR IFNULL(CONCAT(',',DATA_MD04),'') = '','',CONCAT(',',DATA_MD04)),
			IF(IFNULL(CONCAT(',',DATA_MD05),'') = ',' OR IFNULL(CONCAT(',',DATA_MD05),'') = '','',CONCAT(',',DATA_MD05)),
			IF(IFNULL(CONCAT(',',DATA_MD06),'') = ',' OR IFNULL(CONCAT(',',DATA_MD06),'') = '','',CONCAT(',',DATA_MD06)),
			IF(IFNULL(CONCAT(',',DATA_MD07),'') = ',' OR IFNULL(CONCAT(',',DATA_MD07),'') = '','',CONCAT(',',DATA_MD07)),
			IF(IFNULL(CONCAT(',',DATA_MD08),'') = ',' OR IFNULL(CONCAT(',',DATA_MD08),'') = '','',CONCAT(',',DATA_MD08)),
			IF(IFNULL(CONCAT(',',DATA_MD09),'') = ',' OR IFNULL(CONCAT(',',DATA_MD09),'') = '','',CONCAT(',',DATA_MD09)),
			IF(IFNULL(CONCAT(',',DATA_MD10),'') = ',' OR IFNULL(CONCAT(',',DATA_MD10),'') = '','',CONCAT(',',DATA_MD10)))
				   AS "dataMdT"
        ,SEAR_IDX	   AS "searIdx"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN 'open'
		      ELSE 'closed'
		 END           AS "state"
		,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"
		,(SELECT COUNT(BORD_PNO)
		    FROM SYS_BORD
		   WHERE SYS_ID    = A.SYS_ID
		     AND BORD_GRUP = A.BORD_GRUP
		     AND BORD_PNO  = A.BORD_NO
		)              AS "replyCnt"
		,CASE WHEN BORD_TYPE = 'ALL' THEN 'All user'
		      WHEN BORD_TYPE = 'DLR' THEN 'All dealer'
		      ELSE CONCAT('Specific dealer :  ',(SELECT GROUP_CONCAT(TGT_USER_ID)
											    FROM SYS_BORD_TGT
											   WHERE SYS_ID    = A.SYS_ID
											     AND BORD_GRUP = A.BORD_GRUP
											     AND BORD_NO  = A.BORD_NO
											)) END           AS  "target"
		,CASE WHEN BORD_TYPE = 'ALL' THEN ''
		      WHEN BORD_TYPE = 'DLR' THEN ''
		      ELSE(SELECT GROUP_CONCAT(TGT_USER_ID)
				    FROM SYS_BORD_TGT
				   WHERE SYS_ID    = A.SYS_ID
				     AND BORD_GRUP = A.BORD_GRUP
				     AND BORD_NO  = A.BORD_NO)  END	 AS		"targetValue"
		,(SELECT FILE_NAME
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		     AND THUMB_NAIL = "Y"
		     limit 1 )              AS "thumbNail"
		,LANGUAGE

              ,BORD_TEXT  AS "bordText"
          FROM SYS_BORD A
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Board.insert
DROP PROCEDURE IF EXISTS sp_Board_insert;
CREATE PROCEDURE sp_Board_insert(IN p_LANGUAGE TEXT, IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_dataGrp1 TEXT, IN p_dataGrp2 TEXT, IN p_dataGrp3 TEXT, IN p_dataGrp4 TEXT, IN p_dataMd01 TEXT, IN p_dataMd02 TEXT, IN p_dataMd03 TEXT, IN p_dataMd04 TEXT, IN p_dataMd05 TEXT, IN p_dataMd06 TEXT, IN p_dataMd07 TEXT, IN p_dataMd08 TEXT, IN p_dataMd09 TEXT, IN p_dataMd10 TEXT, IN p_dataSer1 TEXT, IN p_dataSer2 TEXT, IN p_dataSer3 TEXT, IN p_dataSer4 TEXT, IN p_dataSer5 TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_justOne TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_searIdx TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' INSERT
          INTO SYS_BORD
             (
           SYS_ID
         , BORD_NO
         , BORD_GRUP
         , BORD_TITLE
         , READ_CNT
         , BORD_SEQ
         , USE_FLAG
         , REGI_ID
         , REGI_DATE
         , CHNG_ID
         , CHNG_DATE ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_PNO ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT ');
    END IF;
    IF p_dataGrp1  IS NOT NULL AND p_dataGrp1  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_GRP1 ');
    END IF;
    IF p_dataGrp2  IS NOT NULL AND p_dataGrp2  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_GRP2 ');
    END IF;
    IF p_dataGrp3  IS NOT NULL AND p_dataGrp3  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_GRP3 ');
    END IF;
    IF p_dataGrp4  IS NOT NULL AND p_dataGrp4  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_GRP4 ');
    END IF;
    IF p_dataSer1  IS NOT NULL AND p_dataSer1  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_SER1 ');
    END IF;
    IF p_dataSer2  IS NOT NULL AND p_dataSer2  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_SER2 ');
    END IF;
    IF p_dataSer3  IS NOT NULL AND p_dataSer3  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_SER3 ');
    END IF;
    IF p_dataSer4  IS NOT NULL AND p_dataSer4  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_SER4 ');
    END IF;
    IF p_dataSer5  IS NOT NULL AND p_dataSer5  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_SER5 ');
    END IF;
    IF p_dataMd01  IS NOT NULL AND p_dataMd01  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD01 ');
    END IF;
    IF p_dataMd02  IS NOT NULL AND p_dataMd02  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD02 ');
    END IF;
    IF p_dataMd03  IS NOT NULL AND p_dataMd03  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD03 ');
    END IF;
    IF p_dataMd04  IS NOT NULL AND p_dataMd04  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD04 ');
    END IF;
    IF p_dataMd05  IS NOT NULL AND p_dataMd05  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD05 ');
    END IF;
    IF p_dataMd06  IS NOT NULL AND p_dataMd06  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD06 ');
    END IF;
    IF p_dataMd07  IS NOT NULL AND p_dataMd07  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD07 ');
    END IF;
    IF p_dataMd08  IS NOT NULL AND p_dataMd08  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD08 ');
    END IF;
    IF p_dataMd09  IS NOT NULL AND p_dataMd09  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD09 ');
    END IF;
    IF p_dataMd10  IS NOT NULL AND p_dataMd10  != '' THEN
        SET @sql = CONCAT(@sql, ' , DATA_MD10 ');
    END IF;
    IF p_searIdx   IS NOT NULL AND p_searIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' , SEAR_IDX ');
    END IF;
    IF p_justOne   IS NOT NULL AND p_justOne   != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_CLS ');
    END IF;
    IF p_LANGUAGE  IS NOT NULL AND p_LANGUAGE  != '' THEN
        SET @sql = CONCAT(@sql, ' , LANGUAGE ');
    END IF;
    SET @sql = CONCAT(@sql, ' )
        VALUES
             (
           ', QUOTE(p_sysId), '
         , ', QUOTE(p_bordNo), '
         , ', QUOTE(p_bordGrup), '
         , TRIM(', QUOTE(p_bordTitle), ')
         , 0
         , 999999999
         , ''Y''
         , ', QUOTE(p_gsUserId), '
         , NOW()
         , ', QUOTE(p_gsUserId), '
         , NOW() ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , FN_CONV_DATE(', QUOTE(p_bordBgn), ') ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , FN_CONV_DATE(', QUOTE(p_bordEnd), ') ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordPno), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_openType), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordText), ' ');
    END IF;
    IF p_dataGrp1  IS NOT NULL AND p_dataGrp1  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataGrp1), ' ');
    END IF;
    IF p_dataGrp2  IS NOT NULL AND p_dataGrp2  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataGrp2), ' ');
    END IF;
    IF p_dataGrp3  IS NOT NULL AND p_dataGrp3  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataGrp3), ' ');
    END IF;
    IF p_dataGrp4  IS NOT NULL AND p_dataGrp4  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataGrp4), ' ');
    END IF;
    IF p_dataSer1  IS NOT NULL AND p_dataSer1  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataSer1), ' ');
    END IF;
    IF p_dataSer2  IS NOT NULL AND p_dataSer2  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataSer2), ' ');
    END IF;
    IF p_dataSer3  IS NOT NULL AND p_dataSer3  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataSer3), ' ');
    END IF;
    IF p_dataSer4  IS NOT NULL AND p_dataSer4  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataSer4), ' ');
    END IF;
    IF p_dataSer5  IS NOT NULL AND p_dataSer5  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataSer5), ' ');
    END IF;
    IF p_dataMd01  IS NOT NULL AND p_dataMd01  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd01), ' ');
    END IF;
    IF p_dataMd02  IS NOT NULL AND p_dataMd02  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd02), ' ');
    END IF;
    IF p_dataMd03  IS NOT NULL AND p_dataMd03  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd03), ' ');
    END IF;
    IF p_dataMd04  IS NOT NULL AND p_dataMd04  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd04), ' ');
    END IF;
    IF p_dataMd05  IS NOT NULL AND p_dataMd05  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd05), ' ');
    END IF;
    IF p_dataMd06  IS NOT NULL AND p_dataMd06  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd06), ' ');
    END IF;
    IF p_dataMd07  IS NOT NULL AND p_dataMd07  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd07), ' ');
    END IF;
    IF p_dataMd08  IS NOT NULL AND p_dataMd08  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd08), ' ');
    END IF;
    IF p_dataMd09  IS NOT NULL AND p_dataMd09  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd09), ' ');
    END IF;
    IF p_dataMd10  IS NOT NULL AND p_dataMd10  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_dataMd10), ' ');
    END IF;
    IF p_searIdx   IS NOT NULL AND p_searIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_searIdx), ' ');
    END IF;
    IF p_justOne   IS NOT NULL AND p_justOne   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_justOne), ' ');
    END IF;
    IF p_LANGUAGE   IS NOT NULL AND p_LANGUAGE   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_LANGUAGE), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Board.update
DROP PROCEDURE IF EXISTS sp_Board_update;
CREATE PROCEDURE sp_Board_update(IN p_LANGUAGE TEXT, IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordSeq TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_dataGrp1 TEXT, IN p_dataGrp2 TEXT, IN p_dataGrp3 TEXT, IN p_dataGrp4 TEXT, IN p_dataMd01 TEXT, IN p_dataMd02 TEXT, IN p_dataMd03 TEXT, IN p_dataMd04 TEXT, IN p_dataMd05 TEXT, IN p_dataMd06 TEXT, IN p_dataMd07 TEXT, IN p_dataMd08 TEXT, IN p_dataMd09 TEXT, IN p_dataMd10 TEXT, IN p_dataSer1 TEXT, IN p_dataSer2 TEXT, IN p_dataSer3 TEXT, IN p_dataSer4 TEXT, IN p_dataSer5 TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_justOne TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_readCnt TEXT, IN p_searIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD
           SET
           CHNG_ID   = ', QUOTE(p_gsUserId), '
         , CHNG_DATE = NOW() ');
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TITLE = TRIM(', QUOTE(p_bordTitle), ') ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT  = ', QUOTE(p_bordText), ' ');
    END IF;
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN   = FN_CONV_DATE(', QUOTE(p_bordBgn), ') ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END   = FN_CONV_DATE(', QUOTE(p_bordEnd), ') ');
    END IF;
    IF p_readCnt   IS NOT NULL AND p_readCnt   != '' THEN
        SET @sql = CONCAT(@sql, ' , READ_CNT   = ', QUOTE(p_readCnt), ' ');
    END IF;
    IF p_bordSeq   IS NOT NULL AND p_bordSeq   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_SEQ   = ', QUOTE(p_bordSeq), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' , DATA_GRP1 = IFNULL(', QUOTE(p_dataGrp1), ','''')
        , DATA_GRP2 = IFNULL(', QUOTE(p_dataGrp2), ','''')
        , DATA_GRP3 = IFNULL(', QUOTE(p_dataGrp3), ','''')
        , DATA_GRP4 = IFNULL(', QUOTE(p_dataGrp4), ','''')
        , DATA_SER1 = IFNULL(', QUOTE(p_dataSer1), ','''')
        , DATA_SER2 = IFNULL(', QUOTE(p_dataSer2), ','''')
        , DATA_SER3 = IFNULL(', QUOTE(p_dataSer3), ','''')
        , DATA_SER4 = IFNULL(', QUOTE(p_dataSer4), ','''')
        , DATA_SER5 = IFNULL(', QUOTE(p_dataSer5), ','''')
        , DATA_MD01 = IFNULL(', QUOTE(p_dataMd01), ','''')
        , DATA_MD02 = IFNULL(', QUOTE(p_dataMd02), ','''')
        , DATA_MD03 = IFNULL(', QUOTE(p_dataMd03), ','''')
        , DATA_MD04 = IFNULL(', QUOTE(p_dataMd04), ','''')
        , DATA_MD05 = IFNULL(', QUOTE(p_dataMd05), ','''')
        , DATA_MD06 = IFNULL(', QUOTE(p_dataMd06), ','''')
        , DATA_MD07 = IFNULL(', QUOTE(p_dataMd07), ','''')
        , DATA_MD08 = IFNULL(', QUOTE(p_dataMd08), ','''')
        , DATA_MD09 = IFNULL(', QUOTE(p_dataMd09), ','''')
        , DATA_MD10 = IFNULL(', QUOTE(p_dataMd10), ','''')
        , SEAR_IDX  = IFNULL(', QUOTE(p_searIdx), ','''')
        , LANGUAGE  = IFNULL(', QUOTE(p_LANGUAGE), ','''') ');
    IF p_justOne  IS NOT NULL AND p_justOne  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_CLS  = ', QUOTE(p_justOne), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID    = ', QUOTE(p_sysId), '
           AND BORD_NO   = ', QUOTE(p_bordNo), '
           AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Board.delete
DROP PROCEDURE IF EXISTS sp_Board_delete;
CREATE PROCEDURE sp_Board_delete(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Board.updateReadCnt
DROP PROCEDURE IF EXISTS sp_Board_updateReadCnt;
CREATE PROCEDURE sp_Board_updateReadCnt(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET READ_CNT  = READ_CNT + 1
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Board.updateDisable
DROP PROCEDURE IF EXISTS sp_Board_updateDisable;
CREATE PROCEDURE sp_Board_updateDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = NOW()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for Board.searchTarget
DROP PROCEDURE IF EXISTS sp_Board_searchTarget;
CREATE PROCEDURE sp_Board_searchTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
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
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,DATE_FORMAT(A.CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' B.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for Board.searchTargetCount
DROP PROCEDURE IF EXISTS sp_Board_searchTargetCount;
CREATE PROCEDURE sp_Board_searchTargetCount(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Board.selectTarget
DROP PROCEDURE IF EXISTS sp_Board_selectTarget;
CREATE PROCEDURE sp_Board_selectTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,DATE_FORMAT(A.CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName"

              ,B.BORD_TEXT  AS "bordText"
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE A.SYS_ID      = ', QUOTE(p_sysId), '
           AND A.BORD_NO     = ', QUOTE(p_bordNo), '
           AND A.BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND A.TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');
    IF p_useFlag IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Board.insertTarget
DROP PROCEDURE IF EXISTS sp_Board_insertTarget;
CREATE PROCEDURE sp_Board_insertTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_item TEXT, IN p_sysId TEXT, IN p_targets TEXT)
BEGIN
    SET @sql = '';
    /* Unhandled XML content commented out */
    IF p_targets IS NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USER_ID = ', QUOTE(p_gsUserId), ' ');
    END IF;
    /* Complex nested IF block commented out:
       IF condition: targets != null
       Content: AND A.USER_ID IN
			<foreach collection="targets" item="item" open="(" close=")" separator=",">
		        #{item}
			</foreach>
    */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Board.updateTarget
DROP PROCEDURE IF EXISTS sp_Board_updateTarget;
CREATE PROCEDURE sp_Board_updateTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD_TGT
           SET CHNG_ID     = ', QUOTE(p_gsUserId), '
             , CHNG_DATE   = NOW() ');
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_CODE = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_NAME = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' , SAVE_IDX  = ', QUOTE(p_saveIdx), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG  = ', QUOTE(p_useFlag), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID      = ', QUOTE(p_sysId), '
           AND BORD_NO     = ', QUOTE(p_bordNo), '
           AND BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Board.updateTargetDisable
DROP PROCEDURE IF EXISTS sp_Board_updateTargetDisable;
CREATE PROCEDURE sp_Board_updateTargetDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = NOW()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Board.deleteTargetAll
DROP PROCEDURE IF EXISTS sp_Board_deleteTargetAll;
CREATE PROCEDURE sp_Board_deleteTargetAll(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD_TGT
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for Board.updateTargetRead
DROP PROCEDURE IF EXISTS sp_Board_updateTargetRead;
CREATE PROCEDURE sp_Board_updateTargetRead(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET READ_DATE   = NOW()
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Board.alterTop
DROP PROCEDURE IF EXISTS sp_Board_alterTop;
CREATE PROCEDURE sp_Board_alterTop(IN p_sysId TEXT)
BEGIN
    SELECT A.SYS_ID
	     , A.BORD_GRUP
	     , A.BORD_NO
	     , A.BORD_TITLE
	     , A.BORD_SEQ
	     , DATE_FORMAT(A.REGI_DATE,'%Y.%m.%d') AS REGI_DATE
	  FROM(
	        SELECT SYS_ID
	             , BORD_GRUP
	             , BORD_NO
	             , BORD_TITLE
	             , BORD_SEQ
	             , REGI_DATE
	          FROM SYS_BORD
	         WHERE SYS_ID = p_sysId
	           AND BORD_GRUP = 'B08'
	           AND BORD_SEQ != 999999999
	         ORDER BY BORD_SEQ ASC) A
	   LIMIT 0,3;
END //

-- Procedure for Board.alterBottom
DROP PROCEDURE IF EXISTS sp_Board_alterBottom;
CREATE PROCEDURE sp_Board_alterBottom(IN p_sysId TEXT)
BEGIN
    SELECT A.SYS_ID
		     , A.BORD_GRUP
		     , A.BORD_NO
		     , A.BORD_TITLE
		     , A.BORD_SEQ
		     , DATE_FORMAT(A.REGI_DATE,'%Y.%m.%d') AS REGI_DATE
		  FROM(
		      SELECT SYS_ID
		           , BORD_GRUP
		           , BORD_NO
		           , BORD_TITLE
		           , BORD_SEQ
		           , REGI_DATE
		        FROM SYS_BORD
		       WHERE SYS_ID = p_sysId
		         AND BORD_GRUP = 'B08'
		         AND BORD_SEQ != 999999999
		         AND NOT EXISTS(SELECT A.SYS_ID
		           , A.BORD_GRUP
		           , A.BORD_NO
		           , A.BORD_TITLE
		           , A.BORD_SEQ
		           , A.REGI_DATE
		        FROM(
		              SELECT SYS_ID
		                   , BORD_GRUP
		                   , BORD_NO
		                   , BORD_TITLE
		                   , BORD_SEQ
		                   , REGI_DATE
		                FROM SYS_BORD
		               WHERE SYS_ID = p_sysId
		                 AND BORD_GRUP = 'B08'
		                 AND BORD_SEQ != 999999999
		               ORDER BY BORD_SEQ ASC) A
		       LIMIT 0,3)
		      UNION ALL
		      SELECT SYS_ID
		           , BORD_GRUP
		           , BORD_NO
		           , BORD_TITLE
		           , BORD_SEQ
		           , REGI_DATE
		        FROM SYS_BORD
		       WHERE SYS_ID = p_sysId
		         AND BORD_GRUP = 'B08'
		         AND BORD_SEQ = 999999999) A
		 ORDER BY BORD_SEQ ASC, REGI_DATE DESC;
END //

-- Procedure for Board.referemceTop
DROP PROCEDURE IF EXISTS sp_Board_referemceTop;
CREATE PROCEDURE sp_Board_referemceTop(IN p_sysId TEXT)
BEGIN
    SELECT A.SYS_ID
		     , A.BORD_GRUP
		     , A.BORD_NO
		     , A.BORD_TITLE
		     , A.BORD_SEQ
		     , DATE_FORMAT(A.REGI_DATE,'%Y.%m.%d') AS REGI_DATE
		  FROM(
		        SELECT SYS_ID
		             , BORD_GRUP
		             , BORD_NO
		             , BORD_TITLE
		             , BORD_SEQ
		             , REGI_DATE
		          FROM SYS_BORD
		         WHERE SYS_ID = p_sysId
		           AND BORD_GRUP = 'B03'
		           AND BORD_SEQ != 999999999
		         ORDER BY BORD_SEQ ASC) A
		 LIMIT 0, 3;
END //

-- Procedure for Board.referemceBottom
DROP PROCEDURE IF EXISTS sp_Board_referemceBottom;
CREATE PROCEDURE sp_Board_referemceBottom(IN p_sysId TEXT)
BEGIN
    SELECT A.SYS_ID
		     , A.BORD_GRUP
		     , A.BORD_NO
		     , A.BORD_TITLE
		     , A.BORD_SEQ
		     , DATE_FORMAT(A.REGI_DATE,'%Y.%m.%d') AS REGI_DATE
		  FROM(
		SELECT SYS_ID
		     , BORD_GRUP
		     , BORD_NO
		     , BORD_TITLE
		     , BORD_SEQ
		     , REGI_DATE
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = 'B03'
		   AND BORD_SEQ != 999999999
		   AND NOT EXISTS(SELECT A.SYS_ID
		     , A.BORD_GRUP
		     , A.BORD_NO
		     , A.BORD_TITLE
		     , A.BORD_SEQ
		     , A.REGI_DATE
		  FROM(
		        SELECT SYS_ID
		             , BORD_GRUP
		             , BORD_NO
		             , BORD_TITLE
		             , BORD_SEQ
		             , REGI_DATE
		          FROM SYS_BORD
		         WHERE SYS_ID = p_sysId
		           AND BORD_GRUP = 'B03'
		           AND BORD_SEQ != 999999999
		         ORDER BY BORD_SEQ ASC) A
		 LIMIT 0, 3)
		UNION ALL
		SELECT SYS_ID
		     , BORD_GRUP
		     , BORD_NO
		     , BORD_TITLE
		     , BORD_SEQ
		     , REGI_DATE
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = 'B03'
		   AND BORD_SEQ = 999999999) A
		 ORDER BY BORD_SEQ ASC, REGI_DATE DESC;
END //

-- Procedure for Board.noticeTop
DROP PROCEDURE IF EXISTS sp_Board_noticeTop;
CREATE PROCEDURE sp_Board_noticeTop(IN p_sysId TEXT)
BEGIN
    SELECT A.SYS_ID
	     , A.BORD_GRUP
	     , A.BORD_NO
	     , A.BORD_TITLE
	     , A.BORD_SEQ
	     , DATE_FORMAT(A.REGI_DATE,'%Y.%m.%d') AS REGI_DATE
	  FROM(
	        SELECT SYS_ID
	             , BORD_GRUP
	             , BORD_NO
	             , BORD_TITLE
	             , BORD_SEQ
	             , REGI_DATE
	          FROM SYS_BORD
	         WHERE SYS_ID = p_sysId
	           AND BORD_GRUP = 'B01'
	           AND BORD_SEQ != 999999999
	           AND BORD_END > DATE_FORMAT(CURDATE(), '%Y-%m-%d')
	         ORDER BY BORD_SEQ ASC) A
	   LIMIT 0,3;
END //

-- Procedure for Board.searchBordDetail
DROP PROCEDURE IF EXISTS sp_Board_searchBordDetail;
CREATE PROCEDURE sp_Board_searchBordDetail(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT SYS_ID        AS "sysId"
		     , BORD_NO       AS "bordNo"
		     , BORD_GRUP     AS "bordGrup"
		     , BORD_TITLE   AS "bordTitle"
		     , (SELECT MENU_DESC
					    FROM SYS_MENU
				     WHERE SYS_ID = p_sysId
					    AND MENU_KEY = BORD_TITLE  )   AS "bordTitle2"
		     , BORD_TYPE     AS "bordType"
		     , BORD_BGN      AS "bordBgn"
		     , BORD_END      AS "bordEnd"
		     , READ_CNT      AS "readCnt"
		     , BORD_SEQ      AS "bordSeq"
		     , BORD_PNO      AS "bordPno"
		     , OPEN_TYPE     AS "openType"
		     , USE_FLAG      AS "useFlag"
		     , REGI_ID       AS "regiId"
		     , DATE_FORMAT(REGI_DATE,'%Y-%m-%d %H:%i:%s') AS "regiDate"
		     , CHNG_ID       AS "chngId"
		     , DATE_FORMAT(CHNG_DATE,'%Y-%m-%d %H:%i:%s')AS "chngDate"
			 ,(SELECT USER_NAME
			     FROM SYS_USER
			    WHERE SYS_ID  = A.SYS_ID
			      AND USER_ID = A.REGI_ID
			  )             AS "regiName"
			 ,(SELECT USER_NAME
			     FROM SYS_USER
			    WHERE SYS_ID  = A.SYS_ID
			      AND USER_ID = A.CHNG_ID
			  )             AS "chngName"
			 , BORD_TEXT  AS "bordText"
		     , 'HELPVIEW' as "gubun"
		  FROM SYS_BORD A
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND BORD_TYPE= 'ALL'
		   AND A.BORD_NO     = p_bordNo;
END //

-- Procedure for Board.searchViewsList
DROP PROCEDURE IF EXISTS sp_Board_searchViewsList;
CREATE PROCEDURE sp_Board_searchViewsList(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT A.TGT_USER_ID AS "tgtUserId"
	      ,A.VNDR_CODE   AS "vndrCode"
	      ,A.VNDR_NAME   AS "vndrName"
	      ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
	                     AS "readDate"
          FROM SYS_BORD_TGT A
         WHERE A.SYS_ID    = ', QUOTE(p_sysId), '
           AND A.BORD_GRUP = ', QUOTE(p_bordGrup), '
           AND A.BORD_NO   = ', QUOTE(p_bordNo), ' ');
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(searchText) and @com.wsc.framework.utils.MybatisUtils@notEmpty(searchKey)
       Content: <choose><when test="searchKey == 'S01'">
					AND (SELECT TGT_USER_ID
					           FROM SYS_BORD_TGT
					          WHERE SYS_ID      = A.SYS_ID
					            AND BORD_NO     = A.BORD_NO
					            AND TGT_USER_ID = A.TGT_USER_ID
					            AND BORD_GRUP   = A.BORD_GRUP) LIKE CONCAT('%',#{searchText},'%')
				</when><when test="searchKey == 'S02'">
					AND (SELECT VNDR_CODE
					           FROM SYS_BORD_TGT
					          WHERE SYS_ID      = A.SYS_ID
					            AND BORD_NO     = A.BORD_NO
					            AND TGT_USER_ID = A.TGT_USER_ID
					            AND BORD_GRUP   = A.BORD_GRUP) LIKE CONCAT('%',#{searchText},'%')
				</when><when test="searchKey == 'S03'">
					AND (SELECT VNDR_NAME
					           FROM SYS_BORD_TGT
					          WHERE SYS_ID      = A.SYS_ID
					            AND BORD_NO     = A.BORD_NO
					            AND TGT_USER_ID = A.TGT_USER_ID
					            AND BORD_GRUP   = A.BORD_GRUP) LIKE CONCAT('%',#{searchText},'%')
				</when><otherwise>
				</otherwise></choose>
    */
    SET @sql = CONCAT(@sql, ' ORDER
	    BY A.READ_DATE ASC, A.TGT_USER_ID ASC ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Board.searchViewsListCount
DROP PROCEDURE IF EXISTS sp_Board_searchViewsListCount;
CREATE PROCEDURE sp_Board_searchViewsListCount(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT COUNT(1)
          FROM SYS_BORD_ADDR A
         WHERE A.SYS_ID    = p_sysId
           AND A.BORD_GRUP = p_bordGrup
           AND A.BORD_NO   = p_bordNo;
END //

-- Procedure for Board.searchBordIndexB17
DROP PROCEDURE IF EXISTS sp_Board_searchBordIndexB17;
CREATE PROCEDURE sp_Board_searchBordIndexB17()
BEGIN
    SELECT SYS_ID
		     , BORD_GRUP
		     , BORD_NO
		     , BORD_TITLE
		     , CONVERT(BORD_TEXT USING utf8) AS BORD_CONTENT
		     , DATE_FORMAT(REGI_DATE, '%b %d. %Y') AS REGI_DATE
		  FROM sys_bord
		 WHERE BORD_GRUP = 'B17'
		 ORDER BY BORD_SEQ ASC, BORD_NO DESC
		 LIMIT 0,10;
END //

-- Procedure for Board.searchBordIndexB99
DROP PROCEDURE IF EXISTS sp_Board_searchBordIndexB99;
CREATE PROCEDURE sp_Board_searchBordIndexB99(IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    CALL sp_search_index_bord(p_sysId, p_gsUserId);
END //

-- Procedure for Board.searchBordIndexB19
DROP PROCEDURE IF EXISTS sp_Board_searchBordIndexB19;
CREATE PROCEDURE sp_Board_searchBordIndexB19()
BEGIN
    SELECT SYS_ID
		     , BORD_GRUP
		     , BORD_NO
		     , BORD_TITLE
		     , CONVERT(BORD_TEXT USING utf8) AS BORD_CONTENT
		     , DATE_FORMAT(REGI_DATE, '%b %d. %Y') AS REGI_DATE
		  FROM sys_bord
		 WHERE BORD_GRUP = 'B18'
		 ORDER BY BORD_SEQ ASC, BORD_NO DESC
		 LIMIT 0,10;
END //

-- Procedure for Board.searchBordImg
DROP PROCEDURE IF EXISTS sp_Board_searchBordImg;
CREATE PROCEDURE sp_Board_searchBordImg(IN p_ATCH_GRUP TEXT, IN p_ATCH_NO TEXT, IN p_fileImagePath TEXT)
BEGIN
    SELECT FILE_NAME
		     , SAVE_NAME
		     , FILE_PATH
		     , FILE_TYPE
		     , FILE_SIZE
		     , CONCAT(p_fileImagePath,FILE_PATH,'/',SAVE_NAME) AS FULL_PATH
		  FROM SYS_FILE
		 WHERE ATCH_GRUP = p_ATCH_GRUP
		   AND ATCH_NO = p_ATCH_NO
		 ORDER BY CASE WHEN THUMB_NAIL = 'Y' THEN 1 ELSE 2 END,FILE_NO;
END //

-- Procedure for Board.searchBordTc
DROP PROCEDURE IF EXISTS sp_Board_searchBordTc;
CREATE PROCEDURE sp_Board_searchBordTc(IN p_gsOrgAuthCode TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    CALL SP_DASH_GET_ORDR_STAT_CNT(p_sysId,p_gsUserId,'en',p_gsOrgAuthCode);
END //

-- Procedure for Board.searchBordAgTc
DROP PROCEDURE IF EXISTS sp_Board_searchBordAgTc;
CREATE PROCEDURE sp_Board_searchBordAgTc(IN p_gsOrgAuthCode TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    CALL SP_DASH_GET_ORDR_AG_STAT_CNT(p_sysId,p_gsUserId,'en',p_gsOrgAuthCode);
END //

-- Procedure for Board.searchBordAgTc04
DROP PROCEDURE IF EXISTS sp_Board_searchBordAgTc04;
CREATE PROCEDURE sp_Board_searchBordAgTc04(IN p_gsOrgAuthCode TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    CALL SP_DASH_GET_ORDR_AG_STAT04_CNT(p_sysId,p_gsUserId,'en',p_gsOrgAuthCode);
END //

-- Procedure for Board.getManualSeries
DROP PROCEDURE IF EXISTS sp_Board_getManualSeries;
CREATE PROCEDURE sp_Board_getManualSeries(IN p_bordGrup TEXT, IN p_sysId TEXT)
BEGIN
    SELECT A.*
	  FROM (
		SELECT DISTINCT(DATA_SER1)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_SER1 IS NOT NULL
		   AND DATA_SER1 != ''
		 UNION
		SELECT DISTINCT(DATA_SER2)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_SER2 IS NOT NULL
		   AND DATA_SER2 != ''
		 UNION
		SELECT DISTINCT(DATA_SER3)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_SER3 IS NOT NULL
		   AND DATA_SER3 != ''
		 UNION
		SELECT DISTINCT(DATA_SER4)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_SER4 IS NOT NULL
		   AND DATA_SER4 != ''
		 UNION
		SELECT DISTINCT(DATA_SER5)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_SER5 IS NOT NULL
		   AND DATA_SER5 != ''
		 UNION
		SELECT DISTINCT(CODE_CD)
		  FROM SYS_CODE
		 WHERE SYS_ID = p_sysId
		   AND CODE_GRUP = 'SERI_TYPE'
		   AND CODE_CD IS NOT NULL
		   AND CODE_CD != ''
        ) A
	ORDER BY DATA_SER1 ASC;;
END //

-- Procedure for Board.getManualModel
DROP PROCEDURE IF EXISTS sp_Board_getManualModel;
CREATE PROCEDURE sp_Board_getManualModel(IN p_bordGrup TEXT, IN p_sysId TEXT)
BEGIN
    SELECT A.*
	  FROM   (
		SELECT DISTINCT(DATA_MD01)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD01 IS NOT NULL
		   AND DATA_MD01 != ''
		 UNION
		SELECT DISTINCT(DATA_MD02)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD02 IS NOT NULL
		   AND DATA_MD02 != ''
		 UNION
		SELECT DISTINCT(DATA_MD03)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD03 IS NOT NULL
		   AND DATA_MD03 != ''
		 UNION
		SELECT DISTINCT(DATA_MD04)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD04 IS NOT NULL
		   AND DATA_MD04 != ''
		 UNION
		SELECT DISTINCT(DATA_MD05)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD05 IS NOT NULL
		   AND DATA_MD05 != ''
		 UNION
		SELECT DISTINCT(DATA_MD06)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD06 IS NOT NULL
		   AND DATA_MD06 != ''
		 UNION
		SELECT DISTINCT(DATA_MD07)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD07 IS NOT NULL
		   AND DATA_MD07 != ''
		 UNION
		SELECT DISTINCT(DATA_MD08)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD08 IS NOT NULL
		   AND DATA_MD08 != ''
		 UNION
		SELECT DISTINCT(DATA_MD09)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD09 IS NOT NULL
		   AND DATA_MD09 != ''
		 UNION
		SELECT DISTINCT(DATA_MD10)
		  FROM SYS_BORD
		 WHERE SYS_ID = p_sysId
		   AND BORD_GRUP = p_bordGrup
		   AND DATA_MD10 IS NOT NULL
		   AND DATA_MD10 != ''
		 UNION
		SELECT DISTINCT(CODE_CD)
		  FROM SYS_CODE
		 WHERE SYS_ID = p_sysId
		   AND CODE_GRUP = 'MODL_CODE'
		   AND CODE_CD IS NOT NULL
		   AND CODE_CD != ''
        ) A
	ORDER BY DATA_MD01 ASC;;
END //

-- Procedure for Board.getRegiUserId
DROP PROCEDURE IF EXISTS sp_Board_getRegiUserId;
CREATE PROCEDURE sp_Board_getRegiUserId(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT REGI_ID
		 FROM SYS_BORD
	    WHERE SYS_ID = p_sysId
	      AND BORD_GRUP =  p_bordGrup
	      AND BORD_NO = p_bordNo;
END //

-- Procedure for Board.dealerCheck
DROP PROCEDURE IF EXISTS sp_Board_dealerCheck;
CREATE PROCEDURE sp_Board_dealerCheck(IN p_item TEXT, IN p_sysId TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(*)  AS CNT
	        FROM DEAL_MAST
	       WHERE SYS_ID  = ', QUOTE(p_sysId), '
            AND DEAL_CODE IN ');
    /* FOREACH block commented out */
    SET @sql = CONCAT(@sql, ' (NULL) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Board.editCheck
DROP PROCEDURE IF EXISTS sp_Board_editCheck;
CREATE PROCEDURE sp_Board_editCheck(IN p_gsUserId TEXT)
BEGIN
    SELECT fn_get_board_editYN(p_gsUserId);
END //

-- Procedure for Board.searchChartBizPlan
DROP PROCEDURE IF EXISTS sp_Board_searchChartBizPlan;
CREATE PROCEDURE sp_Board_searchChartBizPlan(IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    CALL sp_search_chart_biz_plan(p_sysId, p_gsUserId);
END //

-- Procedure for Board.searchDailySalesReport
DROP PROCEDURE IF EXISTS sp_Board_searchDailySalesReport;
CREATE PROCEDURE sp_Board_searchDailySalesReport(IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    CALL sp_search_daily_sale_report(p_sysId, p_gsUserId);
END //

-- Procedure for Board.getDashDealInfo
DROP PROCEDURE IF EXISTS sp_Board_getDashDealInfo;
CREATE PROCEDURE sp_Board_getDashDealInfo(IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    CALL sp_get_dash_deal_info(p_sysId, p_gsUserId);
END //

-- Procedure for Board.searchBordRts04
DROP PROCEDURE IF EXISTS sp_Board_searchBordRts04;
CREATE PROCEDURE sp_Board_searchBordRts04(IN p_gsOrgAuthCode TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    CALL SP_DASH_GET_ORDR_STR04(p_sysId,p_gsUserId,'en',p_gsOrgAuthCode);
END //

-- Procedure for DealerSearch.search
DROP PROCEDURE IF EXISTS sp_DealerSearch_search;
CREATE PROCEDURE sp_DealerSearch_search(IN p_ADDR_CNTY TEXT, IN p_CHAR_BM TEXT, IN p_DEAL_CODE TEXT, IN p_MybatisUtils TEXT, IN p_SERV_MGR TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
	   A.DEAL_STAT
      ,A.END_DATE
      ,A.DEAL_CODE
      ,A.SHIP_TO
      ,A.DEAL_NAME
      ,A.ADDR_STR
      ,A.REPR_PERS
      ,A.ADDR_CITY
      ,A.ADDR_REGN
      ,A.POST_CODE
      ,A.TEL_NO
      ,A.FAX_NO
      ,A.E_MAIL
      ,A.CHAR_BM
      ,A.SERV_MGR
      ,A.SALE_GRUP
      ,A.LS_SIGN
      ,A.LAB_RATE
      ,A.SIGN_FORM
      ,A.CONT_MAIL_DATE
      ,A.COOP_AD_AGR
      ,A.CRE_DATE
      ,A.BRND_SOLD
      ,A.CHNG_DATE
      ,A.GE_CDF_NO
      ,A.WGO_IDX
      ,A.E_MAIL_RECV ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, '  ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM   DEAL_MAST A
        WHERE
        A.SYS_ID = ', QUOTE(p_sysId), ' ');
    IF p_DEAL_CODE   IS NOT NULL AND p_DEAL_CODE   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.DEAL_CODE like CONCAT(''%'',', QUOTE(p_DEAL_CODE), ',''%'') ');
    END IF;
    IF p_CHAR_BM     IS NOT NULL AND p_CHAR_BM     != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.CHAR_BM     = ', QUOTE(p_CHAR_BM), ' ');
    END IF;
    IF p_ADDR_CNTY   IS NOT NULL AND p_ADDR_CNTY   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.ADDR_CNTY   = ', QUOTE(p_ADDR_CNTY), ' ');
    END IF;
    IF p_SERV_MGR    IS NOT NULL AND p_SERV_MGR    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SERV_MGR    = ', QUOTE(p_SERV_MGR), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ORDER BY A.DEAL_CODE ASC ');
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

-- Procedure for DealerSearch.searchCount
DROP PROCEDURE IF EXISTS sp_DealerSearch_searchCount;
CREATE PROCEDURE sp_DealerSearch_searchCount(IN p_ADDR_CNTY TEXT, IN p_CHAR_BM TEXT, IN p_DEAL_CODE TEXT, IN p_MybatisUtils TEXT, IN p_SERV_MGR TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
        FROM   DEAL_MAST A
        WHERE
        A.SYS_ID = ', QUOTE(p_sysId), ' ');
    IF p_DEAL_CODE   IS NOT NULL AND p_DEAL_CODE   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.DEAL_CODE like CONCAT(''%'',', QUOTE(p_DEAL_CODE), ',''%'') ');
    END IF;
    IF p_CHAR_BM     IS NOT NULL AND p_CHAR_BM     != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.CHAR_BM     = ', QUOTE(p_CHAR_BM), ' ');
    END IF;
    IF p_ADDR_CNTY   IS NOT NULL AND p_ADDR_CNTY   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.ADDR_CNTY   = ', QUOTE(p_ADDR_CNTY), ' ');
    END IF;
    IF p_SERV_MGR    IS NOT NULL AND p_SERV_MGR    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SERV_MGR    = ', QUOTE(p_SERV_MGR), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Alter.search
DROP PROCEDURE IF EXISTS sp_Alter_search;
CREATE PROCEDURE sp_Alter_search(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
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
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN ''open''
		      ELSE ''closed''
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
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
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' A.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for Alter.searchCount
DROP PROCEDURE IF EXISTS sp_Alter_searchCount;
CREATE PROCEDURE sp_Alter_searchCount(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD A
         WHERE
		SYS_ID    = ', QUOTE(p_sysId), '
	AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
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
    IF p_bordPno IS NOT NULL AND p_bordPno != '' THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO = ', QUOTE(p_bordPno), ' ');
    END IF;
    IF (p_bordPno IS NULL OR p_bordPno = '') THEN
        SET @sql = CONCAT(@sql, ' AND BORD_PNO IS NULL ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Alter.select
DROP PROCEDURE IF EXISTS sp_Alter_select;
CREATE PROCEDURE sp_Alter_select(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    SELECT
         SYS_ID        AS "sysId"
        ,BORD_NO       AS "bordNo"
        ,BORD_GRUP     AS "bordGrup"
        ,BORD_TITLE    AS "bordTitle"
        ,BORD_TYPE     AS "bordType"
        ,BORD_BGN      AS "bordBgn"
        ,BORD_END      AS "bordEnd"
        ,READ_CNT      AS "readCnt"
        ,BORD_SEQ      AS "bordSeq"
        ,BORD_PNO      AS "bordPno"
        ,OPEN_TYPE     AS "openType"
        ,USE_FLAG      AS "useFlag"
        ,REGI_ID       AS "regiId"
        ,DATE_FORMAT(REGI_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "regiDate"
        ,CHNG_ID       AS "chngId"
        ,DATE_FORMAT(CHNG_DATE,'%Y-%m-%d %H:%i:%s')
                       AS "chngDate"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )             AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )             AS "chngName"
		,BORD_NO       AS "id"
		,BORD_PNO      AS "parentId"
		,CASE WHEN (SELECT COUNT(*)
		              FROM SYS_BORD
		             WHERE SYS_ID    = A.SYS_ID
		               AND BORD_PNO  = A.BORD_NO
		               AND BORD_GRUP = A.BORD_GRUP) = 0
		      THEN 'open'
		      ELSE 'closed'
		 END           AS "state"
		 ,(SELECT COUNT(Atch_No)
		    FROM SYS_FILE
		   WHERE SYS_ID    = A.SYS_ID
		     AND ATCH_NO   = A.BORD_NO
		     AND ATCH_GRUP = A.BORD_GRUP
		)              AS "fileCnt"

              ,BORD_TEXT  AS "bordText"
          FROM SYS_BORD A
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Alter.insert
DROP PROCEDURE IF EXISTS sp_Alter_insert;
CREATE PROCEDURE sp_Alter_insert(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_sysId TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' INSERT
          INTO SYS_BORD
             (
           SYS_ID
         , BORD_NO
         , BORD_GRUP
         , BORD_TITLE
         , READ_CNT
         , BORD_SEQ
         , USE_FLAG
         , REGI_ID
         , REGI_DATE
         , CHNG_ID
         , CHNG_DATE ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_PNO ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT ');
    END IF;
    SET @sql = CONCAT(@sql, ' )
        VALUES
             (
           ', QUOTE(p_sysId), '
         , ', QUOTE(p_bordNo), '
         , ', QUOTE(p_bordGrup), '
         , ', QUOTE(p_bordTitle), '
         , 0
         , 999999999
         , ''Y''
         , ', QUOTE(p_gsUserId), '
         , NOW()
         , ', QUOTE(p_gsUserId), '
         , NOW() ');
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_bordPno   IS NOT NULL AND p_bordPno   != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordPno), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_openType), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , ', QUOTE(p_bordText), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' ) ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Alter.update
DROP PROCEDURE IF EXISTS sp_Alter_update;
CREATE PROCEDURE sp_Alter_update(IN p_MybatisUtils TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordSeq TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_openType TEXT, IN p_readCnt TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD
           SET
           CHNG_ID   = ', QUOTE(p_gsUserId), '
         , CHNG_DATE = NOW() ');
    IF p_bordTitle IS NOT NULL AND p_bordTitle != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TITLE = ', QUOTE(p_bordTitle), ' ');
    END IF;
    IF p_bordText  IS NOT NULL AND p_bordText  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TEXT  = ', QUOTE(p_bordText), ' ');
    END IF;
    IF p_bordType  IS NOT NULL AND p_bordType  != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_TYPE  = ', QUOTE(p_bordType), ' ');
    END IF;
    IF p_bordBgn   IS NOT NULL AND p_bordBgn   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_BGN   = ', QUOTE(p_bordBgn), ' ');
    END IF;
    IF p_bordEnd   IS NOT NULL AND p_bordEnd   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_END   = ', QUOTE(p_bordEnd), ' ');
    END IF;
    IF p_readCnt   IS NOT NULL AND p_readCnt   != '' THEN
        SET @sql = CONCAT(@sql, ' , READ_CNT   = ', QUOTE(p_readCnt), ' ');
    END IF;
    IF p_bordSeq   IS NOT NULL AND p_bordSeq   != '' THEN
        SET @sql = CONCAT(@sql, ' , BORD_SEQ   = ', QUOTE(p_bordSeq), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG   = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_openType  IS NOT NULL AND p_openType  != '' THEN
        SET @sql = CONCAT(@sql, ' , OPEN_TYPE  = ', QUOTE(p_openType), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID    = ', QUOTE(p_sysId), '
           AND BORD_NO   = ', QUOTE(p_bordNo), '
           AND BORD_GRUP = ', QUOTE(p_bordGrup), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Alter.delete
DROP PROCEDURE IF EXISTS sp_Alter_delete;
CREATE PROCEDURE sp_Alter_delete(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Alter.updateReadCnt
DROP PROCEDURE IF EXISTS sp_Alter_updateReadCnt;
CREATE PROCEDURE sp_Alter_updateReadCnt(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET READ_CNT  = READ_CNT + 1
         WHERE SYS_ID    = p_sysId
           AND BORD_NO   = p_bordNo
           AND BORD_GRUP = p_bordGrup;
END //

-- Procedure for Alter.updateDisable
DROP PROCEDURE IF EXISTS sp_Alter_updateDisable;
CREATE PROCEDURE sp_Alter_updateDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT)
BEGIN
    UPDATE SYS_BORD
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = NOW()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for Alter.searchTarget
DROP PROCEDURE IF EXISTS sp_Alter_searchTarget;
CREATE PROCEDURE sp_Alter_searchTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_end TEXT, IN p_framework TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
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
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,DATE_FORMAT(A.READ_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,DATE_FORMAT(A.CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName" ');
    IF p_start IS NULL or p_end IS NULL THEN
        SET @sql = CONCAT(@sql, ' ,0 AS "rnum" ');
    END IF;
    SET @sql = CONCAT(@sql, ' FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */
    /* Complex nested IF block commented out:
       IF condition: @com.wsc.framework.utils.MybatisUtils@notEmpty(gsSorts)
       Content: <foreach collection="gsSorts" item="sort" open="" close="" separator=",">
		        ${sort}
			</foreach>
    */
    IF (p_gsSorts IS NULL OR p_gsSorts = '') THEN
        SET @sql = CONCAT(@sql, ' B.BORD_SEQ  ASC
			  ,A.REGI_DATE DESC ');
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

-- Procedure for Alter.searchTargetCount
DROP PROCEDURE IF EXISTS sp_Alter_searchTargetCount;
CREATE PROCEDURE sp_Alter_searchTargetCount(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT COUNT(1)
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE
	    A.SYS_ID    = ', QUOTE(p_sysId), '
	AND A.BORD_GRUP = ', QUOTE(p_bordGrup), ' ');
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;
    IF p_bordNo    IS NOT NULL AND p_bordNo    != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.BORD_NO     = ', QUOTE(p_bordNo), ' ');
    END IF;
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_CODE   = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.VNDR_NAME   = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' AND A.SAVE_IDX    = ', QUOTE(p_saveIdx), ' ');
    END IF;
    /* Unhandled XML content commented out */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Alter.selectTarget
DROP PROCEDURE IF EXISTS sp_Alter_selectTarget;
CREATE PROCEDURE sp_Alter_selectTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' SELECT
         A.SYS_ID        AS "sysId"
        ,A.BORD_NO       AS "bordNo"
        ,A.BORD_GRUP     AS "bordGrup"
        ,A.TGT_USER_ID   AS "tgtUserId"
        ,A.VNDR_CODE     AS "vndrCode"
        ,A.VNDR_NAME     AS "vndrName"
        ,A.SAVE_IDX      AS "saveIdx"
        ,DATE_FORMAT(A.READ_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "readDate"
        ,A.USE_FLAG      AS "useFlag"
        ,A.REGI_ID       AS "regiId"
        ,DATE_FORMAT(A.REGI_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "regiDate"
        ,A.CHNG_ID       AS "chngId"
        ,DATE_FORMAT(A.CHNG_DATE,''%Y-%m-%d %H:%i:%s'')
                         AS "chngDate"
        ,B.BORD_TITLE    AS "bordTitle"
        ,B.BORD_TYPE     AS "bordType"
        ,B.BORD_BGN      AS "bordBgn"
        ,B.BORD_END      AS "bordEnd"
        ,B.READ_CNT      AS "readCnt"
        ,B.BORD_SEQ      AS "bordSeq"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.REGI_ID
		 )               AS "regiName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.CHNG_ID
		 )               AS "chngName"
		,(SELECT USER_NAME
		    FROM SYS_USER
		   WHERE SYS_ID  = A.SYS_ID
		     AND USER_ID = A.TGT_USER_ID
		 )               AS "tgtName"

              ,B.BORD_TEXT  AS "bordText"
          FROM SYS_BORD_TGT  A
         INNER JOIN
               SYS_BORD      B
            ON B.SYS_ID      = A.SYS_ID
	       AND B.BORD_NO     = A.BORD_NO
	       AND B.BORD_GRUP   = A.BORD_GRUP
         WHERE A.SYS_ID      = ', QUOTE(p_sysId), '
           AND A.BORD_NO     = ', QUOTE(p_bordNo), '
           AND A.BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND A.TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');
    IF p_useFlag IS NOT NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USE_FLAG    = ', QUOTE(p_useFlag), ' ');
    END IF;

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Alter.insertTarget
DROP PROCEDURE IF EXISTS sp_Alter_insertTarget;
CREATE PROCEDURE sp_Alter_insertTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsLang TEXT, IN p_gsUserId TEXT, IN p_item TEXT, IN p_sysId TEXT, IN p_targets TEXT)
BEGIN
    SET @sql = '';
    /* Unhandled XML content commented out */
    IF p_targets IS NULL THEN
        SET @sql = CONCAT(@sql, ' AND A.USER_ID = ', QUOTE(p_gsUserId), ' ');
    END IF;
    /* Complex nested IF block commented out:
       IF condition: targets != null
       Content: AND A.USER_ID IN
			<foreach collection="targets" item="item" open="(" close=")" separator=",">
		        #{item}
			</foreach>
    */

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Alter.updateTarget
DROP PROCEDURE IF EXISTS sp_Alter_updateTarget;
CREATE PROCEDURE sp_Alter_updateTarget(IN p_MybatisUtils TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_com TEXT, IN p_framework TEXT, IN p_gsUserId TEXT, IN p_notEmpty TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT, IN p_utils TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT, IN p_wsc TEXT)
BEGIN
    SET @sql = '';
    SET @sql = CONCAT(@sql, ' UPDATE SYS_BORD_TGT
           SET CHNG_ID     = ', QUOTE(p_gsUserId), '
             , CHNG_DATE   = NOW() ');
    IF p_vndrCode  IS NOT NULL AND p_vndrCode  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_CODE = ', QUOTE(p_vndrCode), ' ');
    END IF;
    IF p_vndrName  IS NOT NULL AND p_vndrName  != '' THEN
        SET @sql = CONCAT(@sql, ' , VNDR_NAME = ', QUOTE(p_vndrName), ' ');
    END IF;
    IF p_saveIdx   IS NOT NULL AND p_saveIdx   != '' THEN
        SET @sql = CONCAT(@sql, ' , SAVE_IDX  = ', QUOTE(p_saveIdx), ' ');
    END IF;
    IF p_useFlag   IS NOT NULL AND p_useFlag   != '' THEN
        SET @sql = CONCAT(@sql, ' , USE_FLAG  = ', QUOTE(p_useFlag), ' ');
    END IF;
    SET @sql = CONCAT(@sql, ' WHERE SYS_ID      = ', QUOTE(p_sysId), '
           AND BORD_NO     = ', QUOTE(p_bordNo), '
           AND BORD_GRUP   = ', QUOTE(p_bordGrup), '
           AND TGT_USER_ID = ', QUOTE(p_tgtUserId), ' ');

    PREPARE stmt FROM @sql;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END //

-- Procedure for Alter.updateTargetDisable
DROP PROCEDURE IF EXISTS sp_Alter_updateTargetDisable;
CREATE PROCEDURE sp_Alter_updateTargetDisable(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET CHNG_ID     = p_gsUserId
             , CHNG_DATE   = NOW()
             , USE_FLAG    = 'N'
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for Alter.deleteTargetAll
DROP PROCEDURE IF EXISTS sp_Alter_deleteTargetAll;
CREATE PROCEDURE sp_Alter_deleteTargetAll(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT)
BEGIN
    DELETE
          FROM SYS_BORD_TGT
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup;
END //

-- Procedure for Alter.updateTargetRead
DROP PROCEDURE IF EXISTS sp_Alter_updateTargetRead;
CREATE PROCEDURE sp_Alter_updateTargetRead(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT)
BEGIN
    UPDATE SYS_BORD_TGT
           SET READ_DATE   = NOW()
         WHERE SYS_ID      = p_sysId
           AND BORD_NO     = p_bordNo
           AND BORD_GRUP   = p_bordGrup
           AND TGT_USER_ID = p_tgtUserId;
END //

-- Procedure for LSTASearch.search
DROP PROCEDURE IF EXISTS sp_LSTASearch_search;
CREATE PROCEDURE sp_LSTASearch_search(IN p_s_userId TEXT, IN p_sysId TEXT)
BEGIN
    CALL sp_get_lsta_user_search(p_sysId, p_s_userId);
END //

-- Procedure for LSTASearch.searchCount
DROP PROCEDURE IF EXISTS sp_LSTASearch_searchCount;
CREATE PROCEDURE sp_LSTASearch_searchCount(IN p_s_userId TEXT, IN p_sysId TEXT)
BEGIN
    CALL sp_get_lsta_user_search_count(p_sysId, p_s_userId);
END //

-- Procedure for LSTASearch.selectLstaList
DROP PROCEDURE IF EXISTS sp_LSTASearch_selectLstaList;
CREATE PROCEDURE sp_LSTASearch_selectLstaList(IN p_sysId TEXT)
BEGIN
    CALL sp_get_lsta_user_search_list(p_sysId);
END //

DELIMITER ;
