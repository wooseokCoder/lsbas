DELIMITER //

-- Procedure for Board.search
DROP PROCEDURE IF EXISTS sp_Board_search;
CREATE PROCEDURE sp_Board_search(IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_date1 TEXT, IN p_date2 TEXT, IN p_end TEXT, IN p_gsOrgAuthCode TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_language TEXT, IN p_notAnyMore TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchGrp1 TEXT, IN p_searchGrp2 TEXT, IN p_searchGrp3 TEXT, IN p_searchGrp4 TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_todayYn TEXT)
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
CREATE PROCEDURE sp_Board_searchCount(IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_date1 TEXT, IN p_date2 TEXT, IN p_gsOrgAuthCode TEXT, IN p_gsUserId TEXT, IN p_language TEXT, IN p_notAnyMore TEXT, IN p_openType TEXT, IN p_regiId TEXT, IN p_searchGrp1 TEXT, IN p_searchGrp2 TEXT, IN p_searchGrp3 TEXT, IN p_searchGrp4 TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT, IN p_todayYn TEXT)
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
CREATE PROCEDURE sp_Board_insert(IN p_LANGUAGE TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordPno TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_dataGrp1 TEXT, IN p_dataGrp2 TEXT, IN p_dataGrp3 TEXT, IN p_dataGrp4 TEXT, IN p_dataMd01 TEXT, IN p_dataMd02 TEXT, IN p_dataMd03 TEXT, IN p_dataMd04 TEXT, IN p_dataMd05 TEXT, IN p_dataMd06 TEXT, IN p_dataMd07 TEXT, IN p_dataMd08 TEXT, IN p_dataMd09 TEXT, IN p_dataMd10 TEXT, IN p_dataSer1 TEXT, IN p_dataSer2 TEXT, IN p_dataSer3 TEXT, IN p_dataSer4 TEXT, IN p_dataSer5 TEXT, IN p_gsUserId TEXT, IN p_justOne TEXT, IN p_openType TEXT, IN p_searIdx TEXT, IN p_sysId TEXT)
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
CREATE PROCEDURE sp_Board_update(IN p_LANGUAGE TEXT, IN p_bordBgn TEXT, IN p_bordEnd TEXT, IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_bordSeq TEXT, IN p_bordText TEXT, IN p_bordTitle TEXT, IN p_bordType TEXT, IN p_dataGrp1 TEXT, IN p_dataGrp2 TEXT, IN p_dataGrp3 TEXT, IN p_dataGrp4 TEXT, IN p_dataMd01 TEXT, IN p_dataMd02 TEXT, IN p_dataMd03 TEXT, IN p_dataMd04 TEXT, IN p_dataMd05 TEXT, IN p_dataMd06 TEXT, IN p_dataMd07 TEXT, IN p_dataMd08 TEXT, IN p_dataMd09 TEXT, IN p_dataMd10 TEXT, IN p_dataSer1 TEXT, IN p_dataSer2 TEXT, IN p_dataSer3 TEXT, IN p_dataSer4 TEXT, IN p_dataSer5 TEXT, IN p_gsUserId TEXT, IN p_justOne TEXT, IN p_openType TEXT, IN p_readCnt TEXT, IN p_searIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT)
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
CREATE PROCEDURE sp_Board_searchTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_end TEXT, IN p_gsSorts TEXT, IN p_gsUserId TEXT, IN p_saveIdx TEXT, IN p_sort TEXT, IN p_start TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT)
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
CREATE PROCEDURE sp_Board_searchTargetCount(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_useFlag TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT)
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
CREATE PROCEDURE sp_Board_updateTarget(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_gsUserId TEXT, IN p_saveIdx TEXT, IN p_sysId TEXT, IN p_tgtUserId TEXT, IN p_useFlag TEXT, IN p_vndrCode TEXT, IN p_vndrName TEXT)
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
CREATE PROCEDURE sp_Board_searchViewsList(IN p_bordGrup TEXT, IN p_bordNo TEXT, IN p_searchKey TEXT, IN p_searchText TEXT, IN p_sysId TEXT)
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
    SET @sql = CONCAT(@sql, ' (NULL) /* 1=0 */ ');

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

DELIMITER ;
