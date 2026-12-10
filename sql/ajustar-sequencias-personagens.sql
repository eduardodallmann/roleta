-- Execute na mesma conexão do DBeaver que apresentou o erro.
-- Desfaz a transação que falhou antes de iniciar a correção.
ROLLBACK;

BEGIN;

-- Evita inserções concorrentes durante o cálculo do próximo ID.
LOCK TABLE personagens, personagem_frases IN SHARE ROW EXCLUSIVE MODE;

-- false faz o próximo INSERT usar exatamente o valor calculado.
-- Se a tabela estiver vazia, o primeiro ID será 1.
SELECT setval(
  pg_get_serial_sequence('personagens', 'id'),
  COALESCE(MAX(id)::bigint, 0) + 1,
  false
)
FROM personagens;

SELECT setval(
  pg_get_serial_sequence('personagem_frases', 'id'),
  COALESCE(MAX(id)::bigint, 0) + 1,
  false
)
FROM personagem_frases;

COMMIT;

-- Depois, execute novamente 004-personagem-pikachu.sql por completo.
