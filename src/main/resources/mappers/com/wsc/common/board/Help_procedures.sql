DELIMITER //

-- Procedure for Help.search
DROP PROCEDURE IF EXISTS sp_Help_search;
CREATE PROCEDURE sp_Help_search(IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_end TEXT, IN p_gsLang TEXT, IN p_gsSorts TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT)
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
CREATE PROCEDURE sp_Help_searchCount(IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_gsLang TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_todayYn TEXT, IN p_useFlag TEXT)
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
CREATE PROCEDURE sp_Help_select(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordType TEXT, IN p_gsLang TEXT, IN p_menukey TEXT, IN p_sysId TEXT)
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
CREATE PROCEDURE sp_Help_insert(IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_gsLang TEXT, IN p_gsUserId TEXT, IN p_openType TEXT, IN p_sysId TEXT)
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
CREATE PROCEDURE sp_Help_update(IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordSeq TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_gsLang TEXT, IN p_gsUserId TEXT, IN p_openType TEXT, IN p_readCnt TEXT, IN p_sysId TEXT, IN p_useFlag TEXT)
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
CREATE PROCEDURE sp_Help_searchTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_end TEXT, IN p_gsLang TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_saveIdx TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT)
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
CREATE PROCEDURE sp_Help_searchTargetCount(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsLang TEXT, IN p_gsUserId TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT)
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
CREATE PROCEDURE sp_Help_updateTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT)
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

DELIMITER ;
