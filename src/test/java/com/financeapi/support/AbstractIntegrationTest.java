package com.financeapi.support;

import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.postgresql.PostgreSQLContainer;

/**
 * Classe base para testes de integração com PostgreSQL real via Testcontainers.
 * Reutiliza um único container durante toda a suíte para reduzir o tempo de execução.
 */
@ActiveProfiles("test")
public abstract class AbstractIntegrationTest {

	static final PostgreSQLContainer POSTGRES = new PostgreSQLContainer("postgres:17-alpine")
			.withDatabaseName("finance_test")
			.withUsername("finance")
			.withPassword("finance");

	static {
		POSTGRES.start();
	}

	@DynamicPropertySource
	static void configureDatasource(DynamicPropertyRegistry registry) {
		registry.add("spring.datasource.url", POSTGRES::getJdbcUrl);
		registry.add("spring.datasource.username", POSTGRES::getUsername);
		registry.add("spring.datasource.password", POSTGRES::getPassword);
	}

}