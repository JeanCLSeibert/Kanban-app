String normalizeSearchText(String text) {
  var result = text.trim().toLowerCase();

  const withDiacritics = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  const withoutDiacritics = 'aaaaaeeeeiiiiooooouuuucn';

  for (int i = 0; i < withDiacritics.length; i++) {
    result = result.replaceAll(withDiacritics[i], withoutDiacritics[i]);
  }

  return result;
}