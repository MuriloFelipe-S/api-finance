package com.financeapi.common.exception;

/**
 * Exceção lançada quando um recurso solicitado não existe ou não pertence
 * ao usuário autenticado (prevenção contra IDOR). Mapeada para HTTP 404.
 */
public class ResourceNotFoundException extends RuntimeException {
}