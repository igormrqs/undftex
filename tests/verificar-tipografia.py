"""Oraculos F05 sobre fontes, posicoes e raster do PDF, usando a biblioteca padrao."""
import json
from pathlib import Path
import re
import subprocess
import sys
import xml.etree.ElementTree as ET


def execute(*arguments):
    subprocess.run(arguments, check=True, capture_output=True)


def read_ppm(path):
    data = path.read_bytes()
    position = 0

    def token():
        nonlocal position
        while data[position:position + 1].isspace() or data[position:position + 1] == b"#":
            if data[position:position + 1] == b"#":
                position = data.index(b"\n", position)
            position += 1
        start = position
        while not data[position:position + 1].isspace():
            position += 1
        return data[start:position]

    assert token() == b"P6", "Raster deve ser PPM binario"
    width, height, maximum = int(token()), int(token()), int(token())
    assert maximum == 255
    position += 1
    pixels = data[position:]
    assert len(pixels) == width * height * 3, "Raster incompleto"
    return width, height, pixels


def brace_groups(text):
    groups, depth, start = [], 0, 0
    for index, character in enumerate(text):
        if character == "{" and (index == 0 or text[index - 1] != "\\"):
            if depth == 0:
                start = index + 1
            depth += 1
        elif character == "}" and (index == 0 or text[index - 1] != "\\"):
            depth -= 1
            if depth == 0:
                groups.append(text[start:index])
    return groups


def title_text(text):
    text = re.sub(r"\\numberline\s*\{[^}]*\}", "", text)
    text = re.sub(r"\\[A-Za-z@]+\s*(?:\[[^\]]*\])?", "", text)
    return " ".join(text.replace("{", "").replace("}", "").casefold().split())


def verify_titles(path, root, word_pages, entries):
    bbox_pages = [node for node in ET.parse(path.with_name(path.stem + "-bbox.html")).iter()
                  if node.tag.split("}")[-1] == "page"]
    labels = {}
    for line in path.with_suffix(".aux").read_text(encoding="utf-8").splitlines():
        if line.startswith("\\newlabel{"):
            groups = brace_groups(line)
            labels[groups[0]] = brace_groups(groups[1])
    contents = [brace_groups(line) for line in path.with_suffix(".toc").read_text(
        encoding="utf-8").splitlines() if line.startswith("\\contentsline")]
    destinations_output = subprocess.run(["pdfinfo", "-dests", str(path)], check=True,
                                         capture_output=True, text=True, encoding="utf-8").stdout
    destinations = {name: int(page) for page, name in re.findall(
        r'^\s*(\d+)\s+\[.*\]\s+"([^"]+)"', destinations_output, re.MULTILINE)}
    cases = [("Curto", "1", 1), ("Duas", "2", 2), ("Quatro", "3", 4),
             ("Dez", "10", 4), ("Cem", "100", 4), ("Controle", "2.1", 2),
             ("SemNumero", None, 1)]
    results = []
    # Poppler bbox fornece seis casas decimais. 0,05 pt PDF tolera apenas
    # arredondamento de extracao, muito abaixo de um pixel a 144 dpi (0,5 pt).
    tolerance = 0.05
    for name, number, minimum_lines in cases:
        marker = "Fcinco" + name
        occurrences = [(index + 1, word) for index, words in enumerate(word_pages)
                       for word in words if word["text"].casefold() == marker.casefold()]
        assert len(occurrences) == 2, f"{marker}: titulo deve aparecer no sumario e no corpo"
        page, first = occurrences[-1]
        words = word_pages[page - 1]
        sentinel = next(word for word in words if word["text"] == "FcincoTexto" + name + ".")
        heading = [word for word in words if first["top"] - tolerance <= word["top"] < sentinel["top"] - tolerance]
        rows = {}
        for word in heading:
            rows.setdefault(round(word["top"], 2), []).append(word)
        lines = [sorted(row, key=lambda word: word["left"]) for _, row in sorted(rows.items())]
        assert len(lines) >= minimum_lines, f"{marker}: faltam linhas na prova"
        if name in ("Curto", "Duas", "SemNumero"):
            assert len(lines) == minimum_lines, f"{marker}: quantidade de linhas inesperada"
        if number is not None:
            assert [word["text"] for word in lines[0]][:2] == [number, marker.upper()], lines[0]
            differences = [row[0]["left"] - first["left"] for row in lines[1:]]
            assert all(abs(value) <= tolerance for value in differences), (
                f"{marker}: continuacao desalinhada em pt PDF {differences}, tolerancia {tolerance}")
        else:
            assert lines[0][0] == first, "Capitulo sem numero ganhou indicativo"
            differences = []
            page_width = float(bbox_pages[page - 1].attrib["width"])
            text_center = (3 / 2.54 * 72 + page_width - 2 / 2.54 * 72) / 2
            assert abs((lines[0][0]["left"] + lines[0][-1]["right"]) / 2 - text_center) <= tolerance
        body_fonts = [entry for entry in entries if entry["page"] == page
                      and first["top"] * 2 - 3 <= entry["top"] < sentinel["top"] * 2 - 3]
        expected_bold = name != "Controle"
        assert body_fonts and all(entry["size"] == 24 and entry["bold"] is expected_bold and not entry["italic"] for entry in body_fonts), body_fonts
        label = labels["f05:" + name.lower()]
        toc = [groups for groups in contents if marker.casefold() in groups[1].casefold()]
        assert len(toc) == 1 and toc[0][2:4] == [label[1], label[3]], f"{marker}: pagina/destino AUX e sumario divergem"
        assert title_text(toc[0][1]) == title_text(label[2]), f"{marker}: texto do sumario diverge do titulo"
        assert destinations[label[3]] == page, f"{marker}: destino nao aponta ao titulo"
        if number is not None:
            assert label[0] == number and brace_groups(toc[0][1])[0] == number
        toc_page = root.findall("page")[occurrences[0][0] - 1]
        toc_links = [link for link in toc_page.iter("a") if marker.casefold() in "".join(link.itertext()).casefold()]
        assert len(toc_links) == 1 and toc_links[0].attrib["href"].endswith("#" + str(page)), f"{marker}: link do sumario incorreto"
        body_page = root.findall("page")[page - 1]
        reference_nodes = [node for node in body_page.findall("text")
                           if "FcincoTexto" + name + "." in "".join(node.itertext())]
        reference_links = [link for node in reference_nodes for link in node.iter("a")]
        expected_references = [label[1]] if number is None else [number, label[1]]
        assert ["".join(link.itertext()).strip(" ,. ") for link in reference_links] == expected_references, f"{marker}: ref/pageref incorretos"
        assert all(link.attrib["href"].endswith("#" + str(page)) for link in reference_links)
        results.append({"caso": name, "numero": number, "linhas": len(lines),
                        "primeiraLetraX": first["left"], "diferencasPtPDF": differences,
                        "larguraIndicativoPtPDF": first["left"] - lines[0][0]["left"],
                        "paginaFisica": page, "paginaLogica": label[1], "destino": label[3]})
    text = " ".join(entry["text"] for entry in entries)
    assert "FcincoNumeroAntes 100." in text and "FcincoNumeroDepois 100." in text
    widths = [result["larguraIndicativoPtPDF"] for result in results if result["caso"] in ("Quatro", "Dez", "Cem")]
    assert widths[0] < widths[1] < widths[2], "Indicativo deve acompanhar a largura efetiva do numero"
    return {"toleranciaPtPDF": tolerance, "casos": results}


def verify(path, profile):
    xml = path.with_suffix(".xml")
    execute("pdftohtml", "-xml", "-hidden", "-i", "-zoom", "2", str(path), str(xml))
    root = ET.parse(xml).getroot()
    bbox = path.with_name(path.stem + "-bbox.html")
    execute("pdftotext", "-bbox", str(path), str(bbox))
    word_pages = []
    for page in ET.parse(bbox).iter():
        if page.tag.split("}")[-1] == "page":
            word_pages.append([{"text": word.text or "", "left": float(word.attrib["xMin"]),
                                "right": float(word.attrib["xMax"]), "top": float(word.attrib["yMin"])}
                               for word in page.iter() if word.tag.split("}")[-1] == "word"])
    fonts = {font.attrib["id"]: int(font.attrib["size"]) for font in root.iter("fontspec")}
    entries = []
    for page in root.findall("page"):
        for node in page.findall("text"):
            entries.append({"text": "".join(node.itertext()), "page": int(page.attrib["number"]),
                            "left": int(node.attrib["left"]), "top": int(node.attrib["top"]),
                            "width": int(node.attrib["width"]),
                            "size": fonts[node.attrib["font"]],
                            "bold": node.find(".//b") is not None,
                            "italic": node.find(".//i") is not None})

    checks = []

    def marker(name, size, bold=False, italic=False, occurrences=1, heading=False, uppercase=None):
        found = [entry for entry in entries if name.lower() in entry["text"].lower()]
        assert len(found) == occurrences, f"{name}: ocorrencias {len(found)}, esperadas {occurrences}"
        for entry in found:
            assert (entry["size"], entry["bold"], entry["italic"]) == (size, bold, italic), entry
            if uppercase is True:
                assert name.upper() in entry["text"], entry
            elif uppercase is False:
                assert name in entry["text"], entry
        if heading:
            title = found[0]
            words = word_pages[title["page"] - 1]
            titles = [word for word in words if word["text"].lower() == name.lower()]
            assert len(titles) == 1, f"Titulo do sumario ilegivel ou sobreposto: {name}"
            title_word = titles[0]
            numbers = [word for word in words if abs(word["top"] - title_word["top"]) <= 1
                       and word["left"] < title_word["left"] and re.fullmatch(r"\d+(?:\.\d+)*", word["text"])]
            assert numbers and all(entry["right"] + 0.5 <= title_word["left"]
                                   for entry in numbers), f"Indicativo sobrepoe titulo no sumario: {name}"
            assert all(entry["left"] >= 3 / 2.54 * 72 - 0.5 for entry in numbers), "Indicativo fora da margem do sumario"
        checks.extend(found)
        return found

    if profile == "artigo":
        primary = marker("FcincoPrimaria", 24, True, False, occurrences=2, heading=True, uppercase=True)
        marker("FcincoSecundaria", 24, True, False, occurrences=2, heading=True, uppercase=False)
        marker("FcincoTerciaria", 24, True, True, occurrences=2, heading=True, uppercase=False)
    else:
        primary = marker("FcincoPrimaria", 24, True, False, occurrences=2, heading=True, uppercase=True)
        marker("FcincoSecundaria", 24, False, False, occurrences=2, heading=True, uppercase=True)
        marker("FcincoTerciaria", 24, True, False, occurrences=2, heading=True, uppercase=False)
        marker("FcincoQuaternaria", 24, True, True, occurrences=2, heading=True, uppercase=False)
        marker("FcincoQuinaria", 24, False, True, occurrences=2, heading=True, uppercase=False)
    marker("FcincoCorpo", 24)
    quote = marker("FcincoCitacao", 20)[0]
    margin = primary[-1]["left"]
    assert abs(quote["left"] - margin - 4 / 2.54 * 144) <= 2, "Recuo da citacao deve ser 4 cm"
    quote_lines = [entry for entry in entries if entry["page"] == quote["page"]
                   and entry["top"] >= quote["top"] and entry["left"] == quote["left"]
                   and entry["size"] == 20][:3]
    assert len(quote_lines) == 3, "Citacao deve ocupar varias linhas"
    assert all(abs(right["top"] - left["top"] - 12 * 72 / 72.27 * 2) <= 2
               for left, right in zip(quote_lines, quote_lines[1:])), "Citacao deve usar espaco simples"
    for name, label in [("FcincoLegenda", "Figura"), ("FcincoTabela", "Tabela")]:
        captions = [entry for entry in entries if name in entry["text"]]
        assert len(captions) == 2 and [entry["size"] for entry in captions] == [20, 24], captions
        listed = captions[1]
        row = " ".join(entry["text"] for entry in entries if entry["page"] == listed["page"]
                       and abs(entry["top"] - listed["top"]) <= 2)
        assert label in row, f"Prefixo {label} ausente na lista: {row}"
        checks.extend(captions)
    marker("FcincoFonteTabela", 20)
    marker("FcincoFonte", 20, occurrences=2)
    first_note = marker("FcincoNota", 20)[0]
    paragraph = marker("FcincoParagrafo", 20)[0]
    note_lines = [entry for entry in entries if entry["page"] == first_note["page"]
                  and first_note["top"] <= entry["top"] <= paragraph["top"]
                  and entry["size"] == 20]
    assert len(note_lines) >= 3, "Nota precisa ocupar varias linhas"
    assert all(abs(entry["left"] - first_note["left"]) <= 2 for entry in note_lines), note_lines

    # O raster a 144 dpi e o XML a zoom 2 compartilham a escala de 2 px/pt PDF.
    raster = path.with_name(path.stem + "-nota")
    execute("pdftoppm", "-f", str(first_note["page"]), "-l", str(first_note["page"]),
            "-r", "144", "-singlefile", str(path), str(raster))
    width, height, pixels = read_ppm(raster.with_suffix(".ppm"))
    longest = 0
    for y in range(max(0, first_note["top"] - 40), min(height, first_note["top"])):
        run = 0
        for x in range(width):
            offset = (y * width + x) * 3
            dark = max(pixels[offset:offset + 3]) < 100
            run = run + 1 if dark else 0
            longest = max(longest, run)
    expected = 5 / 2.54 * 144
    assert abs(longest - expected) <= 3, f"Filete {longest}px, esperado {expected}px"
    text = "\n".join(entry["text"] for entry in entries)
    assert "??" not in text and "FcincoFim" in text, "Conteudo ou referencia cruzada incompleta"
    output = {"perfil": profile, "aprovado": True, "fontes": checks,
              "filetePixels": longest, "fileteCm": longest / 144 * 2.54,
              "linhasNota": note_lines}
    if profile != "artigo":
        output["titulosMultilinha"] = verify_titles(path, root, word_pages, entries)
    path.with_name(path.stem + "-resultado.json").write_text(
        json.dumps(output, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"F05 {profile}: fontes, hierarquia, sumario, citacao, captions e nota aprovados")


if __name__ == "__main__":
    verify(Path(sys.argv[1]), sys.argv[2])
