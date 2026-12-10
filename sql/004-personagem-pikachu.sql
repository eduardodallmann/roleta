-- PostgreSQL. Execute após 001-personagens.sql.
-- Pode ser repetido: preserva o cadastro, as imagens e o histórico existentes.
-- O ID informado é a voz do Fish Audio; o ID interno é gerado pelo banco.
BEGIN;

INSERT INTO personagens (slug, nome, fish_voice_id, estilo, ordem)
SELECT
  'pikachu',
  'Pikachu',
  '37b4dd16d7354db8a96cf3d960fed6d2',
  'Vocalizações exclusivas do Pikachu, alegres, expressivas e cheias de energia. Usa somente pika, pikapi, pikachu, pi-pika, chu, chu-chu-chu e chuuuu, com repetições, pausas e mudanças de entonação. Nunca usa palavras em português ou outros idiomas, nem pronuncia nomes de pessoas, números, pontos ou horários. A emoção da comemoração aparece apenas no ritmo e nas vocalizações.',
  COALESCE(MAX(ordem), 0) + 1
FROM personagens
ON CONFLICT (slug) DO NOTHING;

-- Adaptações originais para a roleta, sem atribuição de citações à obra.
-- Somente vocalizações; não há nomes, pontos ou horários nas falas.
INSERT INTO personagem_frases (personagem_id, tipo, texto, origem)
SELECT p.id, f.tipo, f.texto, 'original'
FROM personagens p
CROSS JOIN (VALUES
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
) AS f(tipo, texto)
WHERE p.slug = 'pikachu'
ON CONFLICT (personagem_id, tipo, texto) DO NOTHING;

-- Inicializa o histórico das equipes existentes, sem simular uma fala já usada.
-- Para novas equipes, a aplicação cria esse registro na primeira geração de voz.
INSERT INTO personagem_historico (time_id, personagem_id)
SELECT t.id, p.id
FROM times t
CROSS JOIN personagens p
WHERE p.slug = 'pikachu'
ON CONFLICT (time_id, personagem_id) DO NOTHING;

COMMIT;
