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
- **Login e usuários**: perfis Master, Secretaria e Professor (professor vê só as próprias turmas); senhas guardadas com PBKDF2. Funciona na versão do Claude, que tem o banco de dados.
- **Ajustes**: nome da igreja e da escola, horário, limites de faltas (seguidas e no trimestre) e pontuação.

## Como roda

A versão em uso fica publicada como artefato no Claude, que fornece o banco de dados compartilhado (`claude.use("db")`).

Aberto fora do Claude (por exemplo, pelo GitHub Pages ou direto no navegador), o sistema entra em **modo demonstração**: tudo funciona, mas os dados ficam só na aba aberta. Para uso real fora do Claude, a camada de dados (`put`, `del` e `listen` no script) pode ser ligada a um banco próprio, como o Supabase ou o Firebase.

## Arquivos

- `index.html`: o sistema inteiro (HTML, CSS e JavaScript).
- `logo.png`: logo da IEADFAZ-Ebenezer.
