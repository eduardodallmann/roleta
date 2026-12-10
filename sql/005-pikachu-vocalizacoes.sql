-- Atualiza um Pikachu já cadastrado por 004-personagem-pikachu.sql.
-- Troca as referências em português por vocalizações e preserva voz e imagem.
BEGIN;

UPDATE personagens
SET estilo = 'Vocalizações exclusivas do Pikachu, alegres, expressivas e cheias de energia. Usa somente pika, pikapi, pikachu, pi-pika, chu, chu-chu-chu e chuuuu, com repetições, pausas e mudanças de entonação. Nunca usa palavras em português ou outros idiomas, nem pronuncia nomes de pessoas, números, pontos ou horários. A emoção da comemoração aparece apenas no ritmo e nas vocalizações.'
WHERE slug = 'pikachu';

-- Referências removidas deixam ultima_frase_id nulo pela chave estrangeira.
-- Equipes e último tema permanecem; reexecutar preserva as novas referências.
WITH novas_falas (tipo, texto) AS (
  VALUES
  ('bordao', 'Pika, pika, pikapi, pika pika pika pika pika pika pika chu!'),
  ('bordao', 'Pikachu, chu-chu-chu, pika pika pika pika pika pika pika pika pika chuuuu!'),
  ('bordao', 'Pi-pika, pi-pika, pika pika pika pika pika chu!'),
  ('frase', 'Pika, pika, pika, pikachu, pika pika pika pika pika pika chu!'),
  ('frase', 'Pikapi! Pika pika, pikachu! Chu-chu, pika pika pika chuuuu!'),
  ('frase', 'Pika pika! Pi-pika, pikapi, pika pika pika pika chu!'),
  ('frase', 'Pikachu! Pika, pikapi! Chu, chu, pika pika pika chuuuu!'),
  ('piada', 'Pi-pika? Pika pika pika! Chu-chu-chu, pika pika pikachu!'),
  ('piada', 'Pikapi, pikapi! Pika pika? Pika! Pikachu, chu-chu!'),
  ('piada', 'Pika? Pika pika, pi-pika! Chu-chu-chu! Pika pika chu!'),
  ('piada', 'Pikachu, pikapi, pika pika pika! Pi-pika, pika, chuuuu!'),
  ('piada', 'Pika pika pika, chu-chu! Pikapi? Pika pika pika pikachu!')
), removidas AS (
  DELETE FROM personagem_frases f
  USING personagens p
  WHERE f.personagem_id = p.id
    AND p.slug = 'pikachu'
    AND NOT EXISTS (
      SELECT 1 FROM novas_falas n
      WHERE n.tipo = f.tipo AND n.texto = f.texto
    )
  RETURNING f.id
)
INSERT INTO personagem_frases (personagem_id, tipo, texto, origem)
SELECT p.id, n.tipo, n.texto, 'original'
FROM personagens p
CROSS JOIN novas_falas n
WHERE p.slug = 'pikachu'
ON CONFLICT (personagem_id, tipo, texto)
DO UPDATE SET origem = 'original', fonte_url = NULL;

COMMIT;
