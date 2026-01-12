DELIMITER //

-- Procedure for BankSearch.search
DROP PROCEDURE IF EXISTS sp_BankSearch_search;
CREATE PROCEDURE sp_BankSearch_search(IN p_DEAL_CODE TEXT, IN p_end TEXT, IN p_start TEXT, IN p_sysId TEXT)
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
CREATE PROCEDURE sp_BankSearch_searchCount(IN p_DEAL_CODE TEXT, IN p_sysId TEXT)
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

DELIMITER ;
