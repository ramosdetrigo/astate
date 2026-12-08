# Trabalho final Inteligência Computacional pra Jogos
Aluna: Júlia Andrade Ramos
Matrícula: 558279

Pequeno exemplo de jogo de correr de zumbis: zumbis tem 3 **estados**, patrulhar, perseguir e farejar. 

Eles procuram caminhos aleatórios e perseguem o player pelo labirinto usando **a-star**.

Ele executa o a-star utilizando um Seek/Arrive simples, caminhando em direção a cada "waypoint" e "teleportando" diretamente para ele quando o passo é maior que a distância até o waypoint.

```
patrulhar -----viu-player----> perseguir
perseguir ----perdeu-player--> farejar
farejar   -----viu-player----> perseguir
farejar   -----timeout-3s----> patrulhar
```

Feito em [`Love2D`](https://love2d.org/) (linguagem de programação `lua`)

Para rodar basta ter o Love2D instalado no sistema e executar `love .` na pasta raiz. (Ou arrastar a pasta para o executável do love2d no windows.)

Práticas de engsoft:
- programação orientada a objetos
- composição
- objetivos anotados em um pequeno kanban durante o desenvolvimento
