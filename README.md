# Kanban

Aplicativo Flutter para organizar atividades e acompanhar o tempo de execução.

## Execuções de atividades

Cada início cria um registro em `activity_executions`, ligado à atividade por
`activity_id`. Ao encerrar, o Supabase salva `finished_at` e atualiza
`activities.spent_hours` na mesma transação. O detalhe da atividade apresenta
o total e o histórico de execuções.

Para criar o banco do zero, execute `reset_supabase.sql` no SQL Editor do
projeto Supabase. O script apaga as tabelas e os dados do Kanban antes de
recriá-los.

Em uma instalação existente, confirme que `sql/03_backlog_items.sql` e
`sql/04_activity_executions.sql` já foram aplicados e depois execute
`sql/05_activity_creation_and_backlog_promotion.sql` para habilitar cadastro
de atividades, prioridade e conversão transacional do backlog. Execute também
`sql/06_adjustable_execution_finish_time.sql` para habilitar o encerramento com
horário corrigido e `sql/07_activity_observation_and_due_date.sql` para
adicionar observação e prazo. Por fim, execute
`sql/08_activity_completion.sql` para habilitar a conclusão de atividades e
`sql/09_activity_images.sql` para configurar a galeria de imagens no Storage.
Execute `sql/10_activity_status_update.sql` para habilitar a movimentação entre
os status Planejado e Executando pelo quadro.

Na aba **Projeto**, use **Nova atividade** para cadastrar uma atividade com
estimativa, prioridade e, opcionalmente, observação e prazo. Esses dados são
exibidos no detalhe quando preenchidos. Na tela do backlog, **Transformar em atividade**
preenche os dados a partir do item, preserva a prioridade e remove o item
original somente quando a criação termina com sucesso.

Na aba **Quadro**, segure um card e arraste-o entre Planejado e Executando.
Mover um card para Feito pede confirmação; atividades concluídas ficam
bloqueadas para movimentação.

No detalhe da atividade, **Adicionar imagem** abre a galeria do dispositivo.
Após confirmar a prévia, o arquivo é enviado ao bucket `activities` e seu
caminho é registrado em `activity_images`. O bucket aceita imagens JPEG, PNG
ou WebP de até 5 MB. A galeria permite tocar nas miniaturas para visualizar as
imagens em tela cheia.

O upload anônimo é habilitado para fins demonstrativos e restrito ao bucket,
formatos aceitos e tamanho máximo; ainda assim, qualquer cliente pode enviar
imagens para atividades existentes. Não use essa política em produção sem
adicionar autenticação e autorização por usuário. Se o upload funcionar mas a
gravação do vínculo falhar, o caminho do arquivo órfão é registrado no log; o
objeto deve ser removido pelo painel do Storage.

Depois:

1. Copie `.env.example` para `.env` e preencha as credenciais do projeto.
2. Restaure dependências e execute:

   ```sh
   flutter pub get
   flutter run --dart-define-from-file=.env
   ```

Os registros de execução são compartilhados com os demais usuários do app.
Para testar sem Supabase:

```sh
flutter run --dart-define=USE_FAKE_REPOSITORIES=true
```

## Validar

```sh
flutter analyze
flutter test
```
