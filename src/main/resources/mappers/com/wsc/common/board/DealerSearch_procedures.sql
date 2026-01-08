DELIMITER //

-- Procedure for DealerSearch.search
DROP PROCEDURE IF EXISTS sp_DealerSearch_search;
CREATE PROCEDURE sp_DealerSearch_search(IN p_ADDR_CNTY TEXT, IN p_CHAR_BM TEXT, IN p_DEAL_CODE TEXT, IN p_SERV_MGR TEXT, IN p_end TEXT, IN p_start TEXT, IN p_sysId TEXT)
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
CREATE PROCEDURE sp_DealerSearch_searchCount(IN p_ADDR_CNTY TEXT, IN p_CHAR_BM TEXT, IN p_DEAL_CODE TEXT, IN p_SERV_MGR TEXT, IN p_sysId TEXT)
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

DELIMITER ;
