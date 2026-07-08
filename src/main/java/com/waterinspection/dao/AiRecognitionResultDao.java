package com.waterinspection.dao;

import com.waterinspection.model.AiRecognitionCandidate;
import com.waterinspection.model.AiRecognitionResult;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;

public class AiRecognitionResultDao extends BaseDao {
    public long insertResult(Connection connection, AiRecognitionResult result) {
        String sql = "INSERT INTO ai_recognition_result "
                + "(record_id, risk_type, confidence, description, review_status) "
                + "VALUES (?, ?, ?, ?, ?)";
        return insertAndReturnId(
                connection,
                sql,
                result.getRecordId(),
                result.getRiskType(),
                result.getConfidence(),
                result.getDescription(),
                result.getReviewStatus()
        );
    }

    public long insertCandidate(Connection connection, AiRecognitionCandidate candidate) {
        String sql = "INSERT INTO ai_recognition_candidate "
                + "(ai_result_id, risk_type, confidence, description, sort_order) "
                + "VALUES (?, ?, ?, ?, ?)";
        return insertAndReturnId(
                connection,
                sql,
                candidate.getAiResultId(),
                candidate.getRiskType(),
                candidate.getConfidence(),
                candidate.getDescription(),
                candidate.getSortOrder()
        );
    }

    public AiRecognitionResult findById(Connection connection, long id) {
        String sql = "SELECT id, record_id, risk_type, confidence, description, review_status, "
                + "review_user_id, review_comment, recognized_at, reviewed_at "
                + "FROM ai_recognition_result WHERE id = ?";
        AiRecognitionResult result = queryOne(connection, sql, this::mapResult, id);
        if (result != null) {
            result.setCandidates(findCandidates(connection, result.getId()));
        }
        return result;
    }

    public List<AiRecognitionCandidate> findCandidates(Connection connection, long aiResultId) {
        String sql = "SELECT id, ai_result_id, risk_type, confidence, description, sort_order, created_at "
                + "FROM ai_recognition_candidate WHERE ai_result_id = ? ORDER BY sort_order ASC, confidence DESC";
        return query(connection, sql, this::mapCandidate, aiResultId);
    }

    public AiRecognitionResult findLatestByRecordId(Connection connection, long recordId) {
        String sql = "SELECT id, record_id, risk_type, confidence, description, review_status, "
                + "review_user_id, review_comment, recognized_at, reviewed_at "
                + "FROM ai_recognition_result WHERE record_id = ? ORDER BY recognized_at DESC, id DESC LIMIT 1";
        AiRecognitionResult result = queryOne(connection, sql, this::mapResult, recordId);
        if (result != null) {
            result.setCandidates(findCandidates(connection, result.getId()));
        }
        return result;
    }

    public int review(Connection connection, long aiResultId, long reviewUserId, String reviewStatus, String reviewComment) {
        String sql = "UPDATE ai_recognition_result SET review_status = ?, review_user_id = ?, "
                + "review_comment = ?, reviewed_at = NOW() WHERE id = ?";
        return update(connection, sql, reviewStatus, reviewUserId, reviewComment, aiResultId);
    }

    private AiRecognitionResult mapResult(ResultSet resultSet) throws SQLException {
        AiRecognitionResult result = new AiRecognitionResult();
        result.setId(resultSet.getLong("id"));
        result.setRecordId(resultSet.getLong("record_id"));
        result.setRiskType(resultSet.getString("risk_type"));
        result.setConfidence(resultSet.getBigDecimal("confidence"));
        result.setDescription(resultSet.getString("description"));
        result.setReviewStatus(resultSet.getString("review_status"));
        long reviewUserId = resultSet.getLong("review_user_id");
        result.setReviewUserId(resultSet.wasNull() ? null : reviewUserId);
        result.setReviewComment(resultSet.getString("review_comment"));
        result.setRecognizedAt(toLocalDateTime(resultSet.getTimestamp("recognized_at")));
        result.setReviewedAt(toLocalDateTime(resultSet.getTimestamp("reviewed_at")));
        return result;
    }

    private AiRecognitionCandidate mapCandidate(ResultSet resultSet) throws SQLException {
        AiRecognitionCandidate candidate = new AiRecognitionCandidate();
        candidate.setId(resultSet.getLong("id"));
        candidate.setAiResultId(resultSet.getLong("ai_result_id"));
        candidate.setRiskType(resultSet.getString("risk_type"));
        candidate.setConfidence(resultSet.getBigDecimal("confidence"));
        candidate.setDescription(resultSet.getString("description"));
        candidate.setSortOrder(resultSet.getInt("sort_order"));
        candidate.setCreatedAt(toLocalDateTime(resultSet.getTimestamp("created_at")));
        return candidate;
    }

    private java.time.LocalDateTime toLocalDateTime(Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toLocalDateTime();
    }
}
