package com.financeapi.common.domain;

/**
 * Superclasse base (@MappedSuperclass) para entidades JPA.
 * Deve centralizar o identificador (UUID), createdAt e updatedAt (Instant / TIMESTAMPTZ)
 * gerenciados automaticamente pela auditoria do JPA.
 */
public abstract class BaseEntity {
}