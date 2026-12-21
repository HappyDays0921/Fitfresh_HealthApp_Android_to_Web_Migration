package com.kdt.fitfresh.common.exception;

import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.method.annotation.HandlerMethodValidationException;

import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 예외를 명세 1.2절의 에러 응답 형식으로 바꿔 주는 전역 핸들러.
 * 별도의 ErrorResponse 클래스 없이 Map으로 응답을 만든다.
 */
@Slf4j
@RestControllerAdvice
public class GlobalHandler {

    private static final ZoneId SEOUL = ZoneId.of("Asia/Seoul");

    // 업무 예외: 서비스에서 던진 BusinessException
    @ExceptionHandler(BusinessException.class)
    public ResponseEntity<Map<String, Object>> handleBusiness(BusinessException e) {
        ErrorCode code = e.getErrorCode();
        return build(code.getStatus(), code.name(), code.getMessage(), null);
    }

    // @Valid 검증 실패(요청 본문): 어떤 필드가 왜 틀렸는지 errors에 담는다
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<Map<String, Object>> handleValid(MethodArgumentNotValidException e) {
        List<Map<String, String>> errors = e.getBindingResult().getFieldErrors().stream()
                .map(fe -> Map.of(
                        "field", fe.getField(),
                        "reason", fe.getDefaultMessage() == null ? "" : fe.getDefaultMessage()))
                .toList();
        return invalidInput(errors);
    }

    // 쿼리 파라미터·경로 변수 검증 실패(@Min, @Max 등)
    @ExceptionHandler(HandlerMethodValidationException.class)
    public ResponseEntity<Map<String, Object>> handleMethodValidation(HandlerMethodValidationException e) {
        List<Map<String, String>> errors = e.getParameterValidationResults().stream()
                .flatMap(result -> result.getResolvableErrors().stream()
                        .map(err -> Map.of(
                                "field", String.valueOf(result.getMethodParameter().getParameterName()),
                                "reason", err.getDefaultMessage() == null ? "" : err.getDefaultMessage())))
                .toList();
        return invalidInput(errors);
    }

    // 본문을 읽지 못함: JSON 형식 오류, 정의되지 않은 enum 값, 날짜·숫자 형식 오류
    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<Map<String, Object>> handleNotReadable(HttpMessageNotReadableException e) {
        return invalidInput(null);
    }

    // 쿼리 파라미터·경로 변수의 타입 변환 실패 (예: page=abc, date=abc)
    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ResponseEntity<Map<String, Object>> handleTypeMismatch(MethodArgumentTypeMismatchException e) {
        List<Map<String, String>> errors = List.of(Map.of(
                "field", e.getName(),
                "reason", "값의 형식이 올바르지 않습니다."));
        return invalidInput(errors);
    }

    // 필수 쿼리 파라미터 누락
    @ExceptionHandler(MissingServletRequestParameterException.class)
    public ResponseEntity<Map<String, Object>> handleMissingParam(MissingServletRequestParameterException e) {
        List<Map<String, String>> errors = List.of(Map.of(
                "field", e.getParameterName(),
                "reason", "필수 값입니다."));
        return invalidInput(errors);
    }

    // 그 밖의 예상하지 못한 모든 예외: 내용은 숨기고 로그에만 남긴다
    @ExceptionHandler(Exception.class)
    public ResponseEntity<Map<String, Object>> handleUnexpected(Exception e) {
        log.error("예상하지 못한 오류", e);
        return build(HttpStatus.INTERNAL_SERVER_ERROR, "INTERNAL_SERVER_ERROR",
                "서버 내부 오류가 발생했습니다.", null);
    }

    private ResponseEntity<Map<String, Object>> invalidInput(List<Map<String, String>> errors) {
        ErrorCode code = ErrorCode.INVALID_INPUT;
        return build(code.getStatus(), code.name(), code.getMessage(), errors);
    }

    // 명세 1.2절: status, error, message, (errors), timestamp
    private ResponseEntity<Map<String, Object>> build(HttpStatus status, String error, String message,
                                                      List<Map<String, String>> errors) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("status", status.value());
        body.put("error", error);
        body.put("message", message);
        if (errors != null) {
            body.put("errors", errors);
        }
        body.put("timestamp", LocalDateTime.now(SEOUL));
        return ResponseEntity.status(status).body(body);
    }
}
