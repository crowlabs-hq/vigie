const start = performance.now()

setInterval(() => {
  const elapsed = Math.floor((performance.now() - start) / 1000)

  for (const el of document.querySelectorAll('[data-age]')) {
    const s = Number(el.dataset.age) + elapsed
    el.textContent =
      s >= 60 ? `${Math.floor(s / 60)} min(s) ${s % 60} s ago` : `${s} s ago`
  }
}, 1000)
