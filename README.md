# VIctory-GTX1060-ES

```text

                      .--+=*+*+#+*++-  :=====-.
                 -+*%%@%#**+====-==+=:.+#@@@%@@@=
             :*#@%#*=-:.     ......    .=##@@@@@@+ -:
          .*%@%#=:.  . :.-.:.:+@@+:.:.-.:.-=+***+::*##=.
        :#@@#+:.  :::.:.   .:=@#*%-:    .:.::: :+*#%@###=
       *@@#=:  .::.       ::%@=::-%*:.       .:::-*##@@##*:
     -@@%+:  .::.        :=@#:.  .:*%-:        .:::=%##@%**-
    -@@%=.  ::. +%:  ====#@==========%*====.+%.. .::.#%%@%**-
   .@%%+: .:-   #@*--.:=@%:=-  ::  -=:*%-:=+#@+=.  -:.#%#@%**.
   #%@+-  .-     .--::#@=:..@#.==.#@. :-%+:..:      -..@%%@#*=
  .@%@+: .::       :=@%::.=+:#@@@#+.+=..:*%-:       ::.*@%@#++
  :@%%+: :-:     .:#@+:-+#%.*@@@@%#+.%#+-:=%+:.     :-:+@#@%++
  .@%%+- .::    :-@%-:   .=+.+*##*=.+=.   .:*%-:    ::.*@%@#+=
   %%@#+. .-  .:*@+:.      .@#.==.#@.      .:=%+:.  -..@%%@*+:
   -@%%*= .:-.-@@-:........==..::..==........::#%-.-:.#@%@#+-
    =%%%#+. :@@@++++++++++++++++++++++++++++++++@@@:.#@%@%+=.
     =%%@#*- .::................................::.-@@@@#+-.
      :*#%%#*- .::.                          .::.-%@@@%*=:
        -##%%%#+: :::.:.                .:.::::*@@@@%*=-.
          -+##%%%#*=:. :.-.:.:.::.:.:.-.: -+#@@@@%#+=:.
            .=+##%%@%%##++==-:::::-==**#%@@@@%%#+=:.
                :-++##%#@%@%@%@%@@@@@@%@%%**=--..
                    .:--==++*+*+*+*++==--::.

```

**Registro técnico de cómo se comporta un renderizador pesado en una placa de 2016 con 6 GB de memoria.**

### I · Qué se investigó

```text
+-[ LÍMITES ]--------------+
|                          |
| PLACA   GTX 1060 6 GB    |
| CPU     Core i5-8400     |
| CÓDIGO  Rust             |
|                          |
+--------------------------+
```

- **Memoria de video:** qué se puede reducir antes de quedarse sin espacio.
- **CPU:** cómo repartir el trabajo entre seis núcleos sin frenar el render.
- **Carga:** cuánto depende del disco y cuánto de la descompresión.

### II · Origen

Este repositorio deriva de proyectos de terceros, entre ellos VIctory y PascalVODKA. Varios de esos repositorios ya no están disponibles por un reclamo de derechos de autor de Take-Two Interactive.

### III · Alcance

- No incluye archivos del juego.
- No está afiliado a Take-Two Interactive ni a Rockstar Games.
- Esta página no ofrece instalación ni soporte.

### IV · Licencia

GPL-3.0. El texto está en [LICENSE](LICENSE). Los derechos del código de terceros son de sus autores.

<div align="center"><sub><code>azoth · gemini · orpimentum · rubedo · antimonium</code></sub></div>
