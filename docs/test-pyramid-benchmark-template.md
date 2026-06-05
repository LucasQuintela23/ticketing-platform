# Test Pyramid Benchmark Report Template

Este template padroniza a coleta de resultados para comparar o mesmo fluxo de negocio em tres camadas de teste:

1. Unit
2. Integration
3. E2E

## Escopo do Experimento

Fluxo funcional unico que deve ser validado em todas as camadas:

1. Inicio da compra/login
2. Sala de espera liberada
3. Selecao de assento
4. Criacao da intencao de pagamento
5. Confirmacao do pagamento com status `TICKET_ISSUED`
6. Expiracao do carrinho apos 10 minutos

Regra metodologica:

1. Mesmo fluxo funcional em todas as camadas
2. Mudanca apenas do nivel tecnico de isolamento
3. Execucao por rodadas para reduzir variancia

## Tabela de Benchmark por Rodada

| rodada | camada | suite | fluxo | testes_total | testes_pass | testes_fail | tempo_total_s | tempo_medio_s | desvio_padrao_s | flakiness_pct | setup_min | manutencao_min | observacoes |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | unit | test_ticket_service | compra_ingresso_fim_a_fim_equivalente | 6 | 6 | 0 | 0.04 | 0.0067 | 0.0012 | 0.0 | 5 | 10 | |
| 1 | integration | test_payment_integration | compra_ingresso_fim_a_fim_equivalente | 3 | 3 | 0 | 0.02 | 0.0067 | 0.0010 | 0.0 | 10 | 20 | |
| 1 | e2e | ticketing.spec | compra_ingresso_fim_a_fim_equivalente | 3 | 3 | 0 | 2.70 | 0.90 | 0.12 | 0.0 | 20 | 35 | |
| 2 | unit |  |  |  |  |  |  |  |  |  |  |  | |
| 2 | integration |  |  |  |  |  |  |  |  |  |  |  | |
| 2 | e2e |  |  |  |  |  |  |  |  |  |  |  | |
| 3 | unit |  |  |  |  |  |  |  |  |  |  |  | |
| 3 | integration |  |  |  |  |  |  |  |  |  |  |  | |
| 3 | e2e |  |  |  |  |  |  |  |  |  |  |  | |

## Leituras Recomendadas para o Relatorio Final

1. Tempo medio por camada
2. Variabilidade (desvio padrao)
3. Estabilidade (flakiness)
4. Custo operacional (setup e manutencao)
5. Relacao custo-beneficio por camada
