package com.financeapi.common.web;

/**
 * DTO genérico imutável para padronizar respostas paginadas da API
 * (content, page, size, totalElements, totalPages), evitando expor PageImpl do Spring.
 */
public record PageResponse() {
}