# Análise de Proximidade Geográfica (Coordenadas Ita)

Este projeto demonstra como identificar pares de registros em um dataset que estão a pequenas distâncias geográficas, usando Python, Pandas e Folium. Inclui filtros interativos, visualização em mapa e exportação dos resultados.

## Estrutura do Projeto

- **`notebooks/`**: Jupyter Notebooks com a análise principal (`Analise_Dados_IT.ipynb`) e experimentos.
- **`data/`**: Arquivos CSV de entrada (ignorados no git por privacidade).
- **`scripts/`**: Scripts SQL e utilitários.
- **`results/`**: Mapas gerados em HTML e planilhas de resultados (ignorados no git).

## Principais Etapas da Análise

1.  **Carregamento e limpeza** de dados geográficos.
2.  **Identificação de duplicidade** de coordenadas.
3.  **Seleção da linha mais recente** por ponto único.
4.  **Cálculo de distâncias** (Haversine) entre pares.
5.  **Filtro interativo** e **Visualização em mapa**.

## Como Executar

1.  Instale as dependências:
    ```bash
    pip install -r requirements.txt
    ```

2.  Abra o notebook principal:
    ```bash
    jupyter notebook notebooks/Analise_Dados_IT.ipynb
    ```

3.  Certifique-se de que os dados de entrada (`coord geo.csv`) estejam na pasta `data/` e ajuste o caminho de leitura no notebook se necessário (ex: `../data/coord geo.csv`).
