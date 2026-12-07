# EBD · IEADFAZ-Ebenezer

Sistema de gestão da Escola Bíblica Dominical da IEADFAZ-Ebenezer, numa página web única (`index.html`).

## O que faz

- **Relatórios** por trimestre: presença por domingo, comparação entre turmas, ranking de pontos, quem precisa de atenção e quem mais faltou.
- **Painel do domingo**: presença, visitantes, ofertas, chamadas pendentes e aniversariantes da semana.
- **Chamada pelo celular**: presença, Bíblia e revista (com pontos), lição, oferta e cadastro de visitantes com nome e WhatsApp.
- **Mensagens de um toque pelo WhatsApp**: ausentes, aniversariantes, convite a visitantes, lembrete de aula, aviso a professores e boletim do aluno.
- **Modelos de mensagem** padrão e por turma, com variáveis como `{nome}`, `{turma}`, `{saudacao}`, `{proximo_domingo}` e prévia ao vivo.
- **Pessoas**: alunos, visitantes (com conversão para aluno), turmas e professores; importação por lista colada.
- **Tesouraria**, **pedido de revistas** e **escala de professores**.
- **Login e usuários**: perfis Master, Secretaria e Professor (professor vê só as próprias turmas); senhas guardadas com PBKDF2. No GitHub Pages usa o Supabase Auth; no Claude, login próprio.
- **Ajustes**: nome da igreja e da escola, horário, limites de faltas (seguidas e no trimestre) e pontuação.

## Como roda

O mesmo `index.html` funciona de três jeitos:

| Onde abre | Banco de dados | Login |
|---|---|---|
| **GitHub Pages** (`eliabepereira-capitalfibra.github.io/ebd-ebenezer`) | Supabase | Supabase Auth (e-mail e senha) |
| **Artefato no Claude** | Banco do Claude (`claude.use("db")`) | Login próprio, senhas com PBKDF2 |
| Qualquer lugar com `?demo` no endereço | Nenhum (modo demonstração) | Sem login |

### Supabase

1. No projeto do Supabase, abra **SQL Editor**, cole o conteúdo de `supabase/schema.sql` e clique em **Run**.
2. Em **Authentication → Sign In / Providers → Email**, desative **Confirm email** para que as contas criadas pelo master já possam entrar (opcional).
3. Em **Authentication → URL Configuration**, coloque o endereço do GitHub Pages em **Site URL** (usado nos e-mails de redefinição de senha).

O e-mail definido no script como master entra liberado ao criar a conta em **Primeiro acesso**. Os demais cadastros ficam aguardando o master liberar em **Usuários**, ou são criados direto pelo master.

A chave usada no código é a **publishable** (pública). A segurança fica nas regras de acesso (Row Level Security) do script: só usuários ativos leem e gravam dados, e só o master altera perfis.

## Arquivos

- `index.html`: o sistema inteiro (HTML, CSS e JavaScript).
- `logo.png`: logo da IEADFAZ-Ebenezer.
- `supabase/schema.sql`: tabelas, regras de acesso e gatilhos do banco no Supabase.
