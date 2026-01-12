DELIMITER //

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

DELIMITER ;
