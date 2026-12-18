// Dibuja con KaTeX las fórmulas que pymdownx.arithmatex ha dejado marcadas.
// arithmatex convierte $…$ en \(…\) y $$…$$ en \[…\], así que basta con
// esos dos delimitadores.
document$.subscribe(({ body }) => {
  renderMathInElement(body, {
    delimiters: [
      { left: "\\(", right: "\\)", display: false },
      { left: "\\[", right: "\\]", display: true },
    ],
    throwOnError: false,
  });
});
