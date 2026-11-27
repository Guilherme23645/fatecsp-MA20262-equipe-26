let
    Origem = Folder.Files(pPastaMobilidade),
    SoPlanilhas = Table.SelectRows(
        Origem,
        each Text.Lower([Extension]) = ".xlsx" and not Text.StartsWith([Name], "~$")
    )
in
    SoPlanilhas
