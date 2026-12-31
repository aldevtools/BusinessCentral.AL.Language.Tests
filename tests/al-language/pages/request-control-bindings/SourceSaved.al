report 62223 "LT PQ Saved"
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
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(nGNu; gNu) { ApplicationArea = All; }
                    field(nGCd; gCd) { ApplicationArea = All; }
                    field(nGEn; gEn) { ApplicationArea = All; }
                    field(nGTi; gTi) { ApplicationArea = All; }
                    field(nRNu; R."Nu") { ApplicationArea = All; }
                    field(nRCd; R."Cd") { ApplicationArea = All; }
                    field(nREn; R."En") { ApplicationArea = All; }
                    field(nRTi; R."Ti") { ApplicationArea = All; }
                    field(nANu; aNu[2]) { ApplicationArea = All; }
                    field(nACd; aCd[2]) { ApplicationArea = All; }
                    field(nAEn; aEn[2]) { ApplicationArea = All; }
                    field(nATi; aTi[2]) { ApplicationArea = All; }
                    field(nSNu; sNu) { ApplicationArea = All; }
                    field(nSCd; sCd) { ApplicationArea = All; }
                    field(nSEn; sEn) { ApplicationArea = All; }
                    field(nSTi; sTi) { ApplicationArea = All; }
                }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            L.Add('qc ' + Format(sNu, 0, 9) + ';' + Format(sCd, 0, 9) + ';' + Format(sEn, 0, 9) + ';' + Format(sTi, 0, 9));
        end;

        var
            sNu: Integer;
            sCd: Code[10];
            sEn: Enum "LT PQ Enum";
            sTi: Time;
    }

    var
        R: Record "LT PQ Rec";
        L: Codeunit "LT PQ Log";
        gNu: Integer;
        aNu: array[2] of Integer;
        gCd: Code[10];
        aCd: array[2] of Code[10];
        gEn: Enum "LT PQ Enum";
        aEn: array[2] of Enum "LT PQ Enum";
        gTi: Time;
        aTi: array[2] of Time;

    trigger OnPreReport()
    begin
        L.Add('rep G ' + Format(gNu, 0, 9) + ';' + Format(gCd, 0, 9) + ';' + Format(gEn, 0, 9) + ';' + Format(gTi, 0, 9));
        L.Add('rep R ' + Format(R."Nu", 0, 9) + ';' + Format(R."Cd", 0, 9) + ';' + Format(R."En", 0, 9) + ';' + Format(R."Ti", 0, 9));
        L.Add('rep A ' + Format(aNu[2], 0, 9) + ';' + Format(aCd[2], 0, 9) + ';' + Format(aEn[2], 0, 9) + ';' + Format(aTi[2], 0, 9));
    end;

    procedure Touch()
    begin
    end;
}

reportextension 62223 "LT PQ Saved X" extends "LT PQ Saved"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                group(XG)
                {
                    field(nXNu; xNu) { ApplicationArea = All; }
                    field(nXCd; xCd) { ApplicationArea = All; }
                    field(nXEn; xEn) { ApplicationArea = All; }
                    field(nXTi; xTi) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        LX: Codeunit "LT PQ Log";
        xNu: Integer;
        xCd: Code[10];
        xEn: Enum "LT PQ Enum";
        xTi: Time;

    trigger OnPreReport()
    begin
        LX.Add('rep X ' + Format(xNu, 0, 9) + ';' + Format(xCd, 0, 9) + ';' + Format(xEn, 0, 9) + ';' + Format(xTi, 0, 9));
    end;
}
