package com.financeapi.common.exception;

/**
 * Exceção de domínio lançada quando uma regra de negócio é violada
 * (ex.: saldo insuficiente, categoria incompatível, transferência para a mesma conta).
 * Deve ser mapeada para HTTP 422 (ou 400) no GlobalExceptionHandler.
 */
public class BusinessException extends RuntimeException {
}