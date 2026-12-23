# Funções e ferramentas Bash

Esta pasta reúne scripts pessoais para abrir ferramentas de desenvolvimento, criar túneis, exportar ambientes Conda, consultar ajuda, instalar programas e atualizar o sistema.

## Arquivos

| Arquivo | Função |
| --- | --- |
| `.info.sh` | Define `info`, com instruções e comandos detalhados para instalação e atualização. |
| `.instalar.sh` | Instala ferramentas e dependências por módulo. É executado com `bash`. |
| `.atualizar.sh` | Atualiza sistema e ferramentas; quando um módulo necessário não está instalado, tenta instalá-lo com `.instalar.sh`. Define também `recarregar` e o alias `recarga`. |
| `.disparador_segunda.sh` | Executa `atualizar` automaticamente uma vez por segunda-feira em uma sessão Bash interativa; registra apenas data, horário e status e usa um lock para evitar duplicidade. |
| `.limpar.sh` | Define `limpar` para remover pacotes e limpar o cache do APT. |
| `.reduzir-ram.sh` | Define `reduzir-ram` para inspecionar e reduzir o uso de memória no WSL e no Windows hospedeiro. |
| `.abrir-dev.sh` | Define `abrir` e `abrir-dev` para iniciar aplicativos de desenvolvimento, principalmente em WSL2. |
| `.tunnels.sh` | Define os comandos `tunnel` e `tunel` para operações de túnel. |
| `.export.sh` | Define `export-env` e o alias `exp` para exportar um ambiente Conda. |

## Carregar os comandos no Bash

Adicione estas linhas ao `~/.bashrc`:

```bash
source "$HOME/.bash_functions/.info.sh"
source "$HOME/.bash_functions/.atualizar.sh"
source "$HOME/.bash_functions/.disparador_segunda.sh"
source "$HOME/.bash_functions/.limpar.sh"
source "$HOME/.bash_functions/.abrir-dev.sh"
source "$HOME/.bash_functions/.tunnels.sh"
source "$HOME/.bash_functions/.export.sh"

# Só dispara a atualização automática em uma sessão interativa.
if [[ $- == *i* ]]; then
    disparador_segunda
fi
```

Depois, carregue a configuração nesta sessão:

```bash
source ~/.bashrc
```

> `.instalar.sh` é um instalador executável, não uma biblioteca de funções. Use `bash ~/.bash_functions/.instalar.sh ...` para instalar; não é necessário carregá-lo com `source` no `.bashrc`.

## Ajuda

O comando `info` mostra a ajuda disponível:

```bash
info                 # menu geral
info instalar        # módulos e comandos originais de instalação
info atualizar       # etapas e comandos originais de atualização
info limpar          # remoção de pacotes e limpeza do cache APT
```

## Instalar ferramentas

Execute o instalador com o módulo desejado:

```bash
bash ~/.bash_functions/.instalar.sh tudo
bash ~/.bash_functions/.instalar.sh sistema
bash ~/.bash_functions/.instalar.sh conda
bash ~/.bash_functions/.instalar.sh java
bash ~/.bash_functions/.instalar.sh node
bash ~/.bash_functions/.instalar.sh go
bash ~/.bash_functions/.instalar.sh linguagens
bash ~/.bash_functions/.instalar.sh bancos
bash ~/.bash_functions/.instalar.sh visuais
bash ~/.bash_functions/.instalar.sh codex
bash ~/.bash_functions/.instalar.sh kubernetes
bash ~/.bash_functions/.instalar.sh gcc
```

O instalador reúne ferramentas de sistema, Conda/Miniforge, Java, Node.js, Go via Snap (`go`/`golang`), Scala, .NET, bancos de dados, aplicativos gráficos, Codex CLI, Kubernetes (`kubectl`, Minikube e Kompose) e compiladores C/C++. Go usa o canal Snap estável com confinamento clássico. Consulte `info instalar` e `info go` para ver os comandos detalhados.

O script foi preparado para Ubuntu/WSL com Bash, APT, `sudo` e acesso à internet. Alguns módulos usam Snap ou repositórios oficiais dos fornecedores. A instalação de ferramentas não faz backup de arquivos, bancos de dados nem ambientes Conda de projetos.

## Atualizar

```bash
atualizar
atualizar --only-upgrade pacote [pacote...]
atualizar full-upgrade
atualizar go
atualizar --help
```

Sem argumento, o fluxo exibe dez etapas: sistema e Snap (incluindo Go), Conda, Java, Node.js, Scala/.NET, bancos de dados, aplicativos gráficos, Codex CLI, Kubernetes e GCC. `atualizar --only-upgrade pacote [pacote...]` atualiza apenas os pacotes APT indicados e não instala pacotes novos; o APT ignora os que não estiverem instalados. `atualizar full-upgrade` executa somente a etapa APT: atualização das listas, `full-upgrade`, remoção automática de dependências e limpeza do cache. `atualizar go` atualiza apenas o Go pelo Snap. Para módulos ausentes, o fluxo geral tenta chamar o instalador correspondente. Alguns comandos podem pedir a senha do `sudo`; o Conda pode pedir aceitação interativa dos termos dos canais configurados. Veja `info atualizar` e `info go` para os comandos detalhados.

Ao abrir um Bash interativo na segunda-feira, o `~/.bashrc` chama `disparador_segunda`, que executa a atualização geral automaticamente. O arquivo `~/.local/state/disparadores/tarefa_segunda.log` guarda apenas data, horário e status; a saída de `atualizar` permanece visível no terminal. Qualquer tentativa registrada impede uma segunda chamada automática no mesmo dia. A atualização pode pedir a senha do `sudo` ou interação com o Conda. O comando `atualizar` permanece disponível para execução manual em qualquer dia.

## Limpeza de pacotes APT

Use `limpar` com a operação desejada:

```bash
limpar remove pacote             # remove um pacote (pode listar vários)
limpar clean                     # limpa todo o cache local de pacotes
limpar autoremove                # remove dependências que não são mais necessárias
limpar autoclean                 # remove arquivos antigos do cache
limpar ajuda                     # mostra os comandos disponíveis
```

As operações de remoção mantêm a confirmação normal do APT; a função não acrescenta `-y`.

Para recarregar as funções e aliases definidos nesta pasta:

```bash
recarregar
```

## Outros comandos

### Abrir aplicativos

Use `abrir` seguido da ferramenta desejada. O menu inclui atalhos próprios para Toolbox, MySQL Workbench, MongoDB Compass, pgAdmin, VS Code, k6 Studio, Postman, IntelliJ IDEA e PyCharm. O Toolbox instalado localmente é iniciado por `abrir toolbox`; os atalhos `abrir k6`, `abrir postman`, `abrir idea` e `abrir pycharm` também aceitam argumentos de projeto, por exemplo `abrir idea ~/projetos/meu-projeto`. Para outros programas executáveis encontrados no `PATH`, use `abrir <comando> [argumentos]`, por exemplo `abrir firefox`. Consulte `info abrir` e `.abrir-dev.sh`.

### Túneis

O comando `tunnel tcp` usa Localtonet para expor o serviço TCP do banco de dados. O script lê o token do alias `tokenTunnel` definido no `~/.bashrc`; mantenha o valor configurado nesse arquivo e não publique o token.

```bash
tunnel tcp
tunnel tcp ngrok mysql
tunnel web
```

Para usar Ngrok, configure sua conta e autenticação manualmente conforme as instruções do Ngrok. `tunnel tcp ngrok mysql` inicia o túnel TCP da porta 3306; `tunnel web` inicia o túnel HTTP da porta 3000. O comando `tunnel tcp ngrok` sem `mysql` não é uma forma válida de iniciar o túnel.

Para usar Localtonet, instale/configure o cliente manualmente e defina o alias `tokenTunnel` no `~/.bashrc` com o token da sua conta. Depois, recarregue o shell (`source ~/.bashrc`). O token é uma credencial: não o compartilhe nem o coloque em arquivos públicos. `tunel` apresenta uma mensagem de orientação; os aliases `tcp` e `web` também mostram instruções de uso.

### Exportar ambiente Conda

```bash
export-env nome-do-ambiente
```

O arquivo `environment.yml` é criado no diretório atual e não inclui o caminho local do prefixo do ambiente. `exp` é um alias para `export-env`.

### Reduzir o uso de RAM

```bash
reduzir-ram          # mostra os maiores processos e permite escolher um para encerrar
reduzir-ram --listar # apenas mostra o resumo de memória e os processos
reduzir-ram --windows # inspeciona/gerencia processos com janela no Windows hospedeiro
reduzir-ram --wsl     # limita a operação ao WSL
reduzir-ram --ajuda  # mostra as opções
```

O comando padrão mostra primeiro o WSL e depois o Windows hospedeiro. No Windows, lista o uso de memória física e os processos; permite pedir o fechamento normal de janelas selecionadas. No WSL, envia `SIGTERM` após escolha e confirmação. Não desinstala, não encerra à força, protege processos essenciais e protege programas Microsoft quando detecta uma atualização ativa. `vmmemWSL` representa a VM do WSL; desligá-la encerra todas as distribuições e sessões WSL. Salve o trabalho antes de fechar aplicativos.

## Erro ao carregar o plugin `repo` do Conda

Se aparecer algo como:

```text
Error while loading conda entry point: repo
cannot import name 'CondaSubcommand' from 'conda.plugins'
```

o plugin opcional `conda-repo-cli` instalado no ambiente `base` está tentando importar uma interface que não está disponível nessa versão do Conda. Se você não usa os comandos `conda repo`, remova o plugin:

```bash
conda remove -n base conda-repo-cli
```

Se você usa `conda repo`, mantenha o plugin e instale uma versão compatível com a versão do Conda. O comando de remoção altera o ambiente `base`; use-o somente se não precisar desse plugin.
