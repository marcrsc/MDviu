# Teste de equacoes no MDviu

A formula do Fator R:

\[
\text{Fator R}=\frac{\text{Folha de salarios e encargos do periodo}}{\text{Receita bruta total do mesmo periodo}}\times100
\]

Texto com equacao inline \(E = mc^2\) no meio da frase.

Bloco com cifrao duplo (matriz):

$$\begin{pmatrix} a & b \\ c & d \end{pmatrix}$$

Formula com erro de sintaxe (nao deve travar a pagina):

\[ \frac{1}{2 \]

Depois do erro, o texto continua normal.

## Exemplos LaTeX

Mostra o alcance do KaTeX (motor usado pelo MDviu) alem da formula de abertura
deste arquivo — matematica geral, quimica (extensao `mhchem`) e outros usos
comuns. Cada subtitulo abaixo e um exemplo independente, pra servir de
referencia rapida.

### Formulas matematicas basicas

Formula de Bhaskara, potencia, raiz e letra grega:

\[
x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}
\]

Potencia e raiz: \(a^2 + b^2 = c^2\), \(\sqrt[3]{27} = 3\).

Letra grega e simbolo infinito: \(\alpha, \beta, \gamma, \pi, \Delta, \Omega, \infty\).

### Calculo

Limite, derivada, integral, somatorio e produtorio:

\[
\lim_{x \to 0} \frac{\sin x}{x} = 1
\]

\[
\frac{d}{dx}\left(x^n\right) = nx^{n-1}, \qquad \int_0^1 x^2\,dx = \frac{1}{3}
\]

\[
\sum_{i=1}^{n} i = \frac{n(n+1)}{2}, \qquad \prod_{i=1}^{n} i = n!
\]

### Algebra linear e matrizes

Matriz, determinante e vetor:

\[
A = \begin{pmatrix} 1 & 2 \\ 3 & 4 \end{pmatrix}, \qquad \det(A) = 1 \cdot 4 - 2 \cdot 3 = -2
\]

Vetor: \(\vec{v} = (v_1, v_2, v_3)\)

### Equacoes em varias linhas

Sistema de equacoes alinhado pelo `=`:

\[
\begin{aligned}
x + y &= 10 \\
x - y &= 2
\end{aligned}
\]

### Conjuntos, logica e desigualdades

\(A \cup B, \; A \cap B, \; x \in \mathbb{R}, \; \forall x > 0, \; \exists y, \; p \implies q, \; a \leq b \leq c\)

### Estatistica e fisica

Distribuicao normal, e formulas com unidade/notacao cientifica:

\[
f(x) = \frac{1}{\sigma\sqrt{2\pi}} e^{-\frac{1}{2}\left(\frac{x-\mu}{\sigma}\right)^2}
\]

\(E = mc^2, \quad F = ma, \quad v = 3 \times 10^8 \text{ m/s}\)

### Quimica (extensao mhchem)

Reacao balanceada com estado fisico, e equilibrio quimico:

\[
\ce{2H2(g) + O2(g) -> 2H2O(l)}
\]

\[
\ce{N2 + 3H2 <=> 2NH3}
\]

Ion com carga e isotopo:

\(\ce{SO4^2-}\), \(\ce{^{14}_{6}C}\)