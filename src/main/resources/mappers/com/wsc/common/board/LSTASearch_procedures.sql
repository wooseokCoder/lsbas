DELIMITER //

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
