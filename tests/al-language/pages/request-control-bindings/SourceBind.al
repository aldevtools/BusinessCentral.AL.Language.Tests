// the control names differ from the source expressions; ProcessingOnly, for Report.Execute
report 62220 "LT PQ Bind"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Num; Number) { }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(nGCd; gCd) { ApplicationArea = All; }
                    field(nGNu; gNu) { ApplicationArea = All; }
                    field(nGEn; gEn) { ApplicationArea = All; }
                    field(nGDa; gDa) { ApplicationArea = All; }
                    field(nGBo; gBo) { ApplicationArea = All; }
                    field(nRCd; R."Cd") { ApplicationArea = All; }
                    field(nRNu; R."Nu") { ApplicationArea = All; }
                    field(nREn; R."En") { ApplicationArea = All; }
                    field(nRDa; R."Da") { ApplicationArea = All; }
                    field(nRBo; R."Bo") { ApplicationArea = All; }
                    field(nACd; aCd[2]) { ApplicationArea = All; }
                    field(nANu; aNu[2]) { ApplicationArea = All; }
                    field(nAEn; aEn[2]) { ApplicationArea = All; }
                    field(nADa; aDa[2]) { ApplicationArea = All; }
                    field(nABo; aBo[2]) { ApplicationArea = All; }
                    field(nSCd; sCd) { ApplicationArea = All; }
                    field(nSNu; sNu) { ApplicationArea = All; }
                    field(nSEn; sEn) { ApplicationArea = All; }
                    field(nSDa; sDa) { ApplicationArea = All; }
                    field(nSBo; sBo) { ApplicationArea = All; }
                }
            }
        }

        var
            sCd: Code[10];
            sNu: Integer;
            sEn: Enum "LT PQ Enum";
            sDa: Date;
            sBo: Boolean;
    }

    var
        R: Record "LT PQ Rec";
        L: Codeunit "LT PQ Log";
        gCd: Code[10];
        aCd: array[2] of Code[10];
        gNu: Integer;
        aNu: array[2] of Integer;
        gEn: Enum "LT PQ Enum";
        aEn: array[2] of Enum "LT PQ Enum";
        gDa: Date;
        aDa: array[2] of Date;
        gBo: Boolean;
        aBo: array[2] of Boolean;

    trigger OnPreReport()
    begin
        L.Add('rep G ' + Format(gCd, 0, 9) + ';' + Format(gNu, 0, 9) + ';' + Format(gEn, 0, 9) + ';' + Format(gDa, 0, 9) + ';' + Format(gBo, 0, 9));
        L.Add('rep R ' + Format(R."Cd", 0, 9) + ';' + Format(R."Nu", 0, 9) + ';' + Format(R."En", 0, 9) + ';' + Format(R."Da", 0, 9) + ';' + Format(R."Bo", 0, 9));
        L.Add('rep A ' + Format(aCd[2], 0, 9) + ';' + Format(aNu[2], 0, 9) + ';' + Format(aEn[2], 0, 9) + ';' + Format(aDa[2], 0, 9) + ';' + Format(aBo[2], 0, 9));
    end;
}

reportextension 62220 "LT PQ Bind X" extends "LT PQ Bind"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                group(XG)
                {
                    field(nXCd; xCd) { ApplicationArea = All; }
                    field(nXNu; xNu) { ApplicationArea = All; }
                    field(nXEn; xEn) { ApplicationArea = All; }
                    field(nXDa; xDa) { ApplicationArea = All; }
                    field(nXBo; xBo) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        LX: Codeunit "LT PQ Log";
        xCd: Code[10];
        xNu: Integer;
        xEn: Enum "LT PQ Enum";
        xDa: Date;
        xBo: Boolean;

    trigger OnPreReport()
    begin
        LX.Add('rep X ' + Format(xCd, 0, 9) + ';' + Format(xNu, 0, 9) + ';' + Format(xEn, 0, 9) + ';' + Format(xDa, 0, 9) + ';' + Format(xBo, 0, 9));
    end;
}

// the same controls on a report with output, for Report.SaveAs
report 62221 "LT PQ Bind Out"
{
    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Num; Number) { }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(nGCd; gCd) { ApplicationArea = All; }
                    field(nGNu; gNu) { ApplicationArea = All; }
                    field(nGEn; gEn) { ApplicationArea = All; }
                    field(nGDa; gDa) { ApplicationArea = All; }
                    field(nGBo; gBo) { ApplicationArea = All; }
                    field(nRCd; R."Cd") { ApplicationArea = All; }
                    field(nRNu; R."Nu") { ApplicationArea = All; }
                    field(nREn; R."En") { ApplicationArea = All; }
                    field(nRDa; R."Da") { ApplicationArea = All; }
                    field(nRBo; R."Bo") { ApplicationArea = All; }
                    field(nACd; aCd[2]) { ApplicationArea = All; }
                    field(nANu; aNu[2]) { ApplicationArea = All; }
                    field(nAEn; aEn[2]) { ApplicationArea = All; }
                    field(nADa; aDa[2]) { ApplicationArea = All; }
                    field(nABo; aBo[2]) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        L: Codeunit "LT PQ Log";
        gCd: Code[10];
        aCd: array[2] of Code[10];
        gNu: Integer;
        aNu: array[2] of Integer;
        gEn: Enum "LT PQ Enum";
        aEn: array[2] of Enum "LT PQ Enum";
        gDa: Date;
        aDa: array[2] of Date;
        gBo: Boolean;
        aBo: array[2] of Boolean;

    trigger OnPreReport()
    begin
        L.Add('rep G ' + Format(gCd, 0, 9) + ';' + Format(gNu, 0, 9) + ';' + Format(gEn, 0, 9) + ';' + Format(gDa, 0, 9) + ';' + Format(gBo, 0, 9));
        L.Add('rep R ' + Format(R."Cd", 0, 9) + ';' + Format(R."Nu", 0, 9) + ';' + Format(R."En", 0, 9) + ';' + Format(R."Da", 0, 9) + ';' + Format(R."Bo", 0, 9));
        L.Add('rep A ' + Format(aCd[2], 0, 9) + ';' + Format(aNu[2], 0, 9) + ';' + Format(aEn[2], 0, 9) + ';' + Format(aDa[2], 0, 9) + ';' + Format(aBo[2], 0, 9));
    end;
}

reportextension 62221 "LT PQ Bind Out X" extends "LT PQ Bind Out"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                group(XG)
                {
                    field(nXCd; xCd) { ApplicationArea = All; }
                    field(nXNu; xNu) { ApplicationArea = All; }
                    field(nXEn; xEn) { ApplicationArea = All; }
                    field(nXDa; xDa) { ApplicationArea = All; }
                    field(nXBo; xBo) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        LX: Codeunit "LT PQ Log";
        xCd: Code[10];
        xNu: Integer;
        xEn: Enum "LT PQ Enum";
        xDa: Date;
        xBo: Boolean;

    trigger OnPreReport()
    begin
        LX.Add('rep X ' + Format(xCd, 0, 9) + ';' + Format(xNu, 0, 9) + ';' + Format(xEn, 0, 9) + ';' + Format(xDa, 0, 9) + ';' + Format(xBo, 0, 9));
    end;
}

// the control names equal the field name and the array name
report 62222 "LT PQ Same"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field("Cd"; R."Cd") { ApplicationArea = All; }
                    field("En"; R."En") { ApplicationArea = All; }
                    field(aCd; aCd[2]) { ApplicationArea = All; }
                    field(aEn; aEn[2]) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        L: Codeunit "LT PQ Log";
        aCd: array[2] of Code[10];
        aEn: array[2] of Enum "LT PQ Enum";

    trigger OnPreReport()
    begin
        L.Add('rep R ' + Format(R."Cd", 0, 9) + ';' + Format(R."En", 0, 9));
        L.Add('rep A ' + Format(aCd[2], 0, 9) + ';' + Format(aEn[2], 0, 9));
    end;
}
