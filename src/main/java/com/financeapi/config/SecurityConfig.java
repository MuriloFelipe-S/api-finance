package com.financeapi.config;

/**
 * Configura a segurança HTTP da aplicação (Spring Security + JWT stateless).
 * Deve definir o SecurityFilterChain, desabilitar CSRF, configurar CORS,
 * liberar rotas públicas (/api/v1/auth/**, /actuator/health, Swagger)
 * e expor o bean PasswordEncoder (BCryptPasswordEncoder).
 */
public class SecurityConfig {
}