package com.kdt.fitfresh.common.exception;

import lombok.Getter;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;

@Getter
@RequiredArgsConstructor
public enum ErrorCode {
    //공통
    INVALID_INPUT(HttpStatus.BAD_REQUEST,"입력값이 올바르지 않습니다"),
    UNAUTHORIZED(HttpStatus.UNAUTHORIZED,"인증이 실패하였습니다"),
    FORBIDDEN(HttpStatus.FORBIDDEN,"권한이 없습니다"),

    //인증
    LOGIN_FAILED(HttpStatus.UNAUTHORIZED,"로그인에 실패하였습니다"),
    DUPLICATE_LOGIN_ID(HttpStatus.CONFLICT,"이미 사용중인 아이디 입니다"),

    //식습관
    INVALID_FOOD_CATEGORY(HttpStatus.BAD_REQUEST,"해당 식품을 조회할 수 없습니다"),
    FUTURE_DATE_NOT_ALLOWED(HttpStatus.BAD_REQUEST,"날짜 입력이 잘못되었습니다"),
    MEAL_RECORD_NOT_FOUND(HttpStatus.NOT_FOUND,"식습관 기록을 찾을 수 없습니다"),
    AGE_GROUP_NOT_FOUND(HttpStatus.INTERNAL_SERVER_ERROR,"해당 연령대 정보가 서비스에 존재하지 않습니다"),

    //질환
    INVALID_QUESTION(HttpStatus.BAD_REQUEST,"없는 문항입니다"),
    DIAGNOSIS_NOT_FOUND(HttpStatus.NOT_FOUND,"진단 결과가 없습니다"),

    //음식
    FOOD_NOT_FOUND(HttpStatus.NOT_FOUND,"식품을 찾지 못하였습니다");

    private final HttpStatus status;
    private final String message;
}
