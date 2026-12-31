// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Objects of PColErrorTests.al. "PColE State" holds what the running test makes invalid and where.

table 94178 "PColE Row"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; B; Blob) { }
        field(3; MS; MediaSet) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}

codeunit 94178 "PColE State"
{
    SingleInstance = true;

    var
        CurrentKind: Integer;
        CurrentPlace: Integer;

    // Place: 1 = invalid from the parent's OnAfterGetRecord, 2 = the same and the child finds no records,
    // 3 = made invalid by the child's OnAfterGetRecord
    procedure Start(NewKind: Integer; NewPlace: Integer)
    begin
        CurrentKind := NewKind;
        CurrentPlace := NewPlace;
    end;

    procedure Kind(): Integer
    begin
        exit(CurrentKind);
    end;

    procedure Place(): Integer
    begin
        exit(CurrentPlace);
    end;
}

report 94180 "PColE Kinds"
{
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(P; "Integer")
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(cDiv; 10 div VDiv) { }
            column(cMod; 10 mod VMod) { }
            column(cDec; 1.5 / VDec) { }
            column(cDurD; VDur / VDurDiv) { }
            column(cDurI; VDur / VDurInt) { }
            column(cArr; GArr[VIdx]) { }
            column(cJson; JArr.GetText(VJson)) { }
            column(cMedia; GRec.MS.Item(VMedia)) { }
            column(cXml; XList.Get(VXml, XNode)) { }
            column(cList; GList.Get(VList)) { }
            column(cEval; Evaluate(VEvalInt, VEvalText)) { }
            column(cCalcDate; CalcDate(VFormula, 20240101D)) { }
            column(cJsonVal; JVal.AsInteger()) { }
            column(cOver; VOver + 1) { }
            column(cRow; GMiss.PK) { }
            column(cFref; RRef.Field(VFld).Number) { }
            column(cCopy; CopyStr(VText, VPos)) { }
            column(cSel; SelectStr(VSel, 'a,b')) { }

            dataitem(C; "Integer")
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(cNo; Number) { }

                trigger OnPreDataItem()
                begin
                    if State.Place() = 2 then
                        SetRange(Number, 9);
                end;

                trigger OnAfterGetRecord()
                begin
                    if State.Place() = 3 then
                        Spoil(State.Kind());
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Valid();
                if State.Place() in [1, 2] then
                    Spoil(State.Kind());
            end;
        }
    }

    var
        State: Codeunit "PColE State";
        GRec: Record "PColE Row" temporary;
        GMiss: Record "PColE Row" temporary;
        RRef: RecordRef;
        JArr: JsonArray;
        JVal: JsonValue;
        XDoc: XmlDocument;
        XList: XmlNodeList;
        XNode: XmlNode;
        GList: List of [Text];
        GArr: array[3] of Text;
        VDiv, VMod, VDurInt, VIdx, VJson, VMedia, VXml, VList, VEvalInt, VOver, VFld, VPos, VSel : Integer;
        VDec: Decimal;
        VDur, VDurDiv : Duration;
        VEvalText, VFormula, VText : Text;

    local procedure Valid()
    var
        OutS: OutStream;
        InS: InStream;
    begin
        VDiv := 2;
        VMod := 3;
        VDec := 2;
        VDur := 1000;
        VDurDiv := 500;
        VDurInt := 2;
        VIdx := 1;
        GArr[1] := 'one';
        Clear(JArr);
        JArr.Add('j0');
        VJson := 0;
        GRec.PK := 'A';
        GRec.B.CreateOutStream(OutS);
        OutS.WriteText('PICT');
        GRec.B.CreateInStream(InS);
        GRec.MS.ImportStream(InS, 'x');
        GRec.Insert();
        VMedia := 1;
        XmlDocument.ReadFrom('<r><a/></r>', XDoc);
        XDoc.SelectNodes('//a', XList);
        VXml := 1;
        Clear(GList);
        GList.Add('l1');
        VList := 1;
        VEvalText := '5';
        VFormula := '<1D>';
        JVal.SetValue(7);
        VOver := 1;
        GMiss.PK := 'FOUND';
        RRef.Open(Database::"PColE Row", true);
        VFld := 1;
        VText := 'abc';
        VPos := 2;
        VSel := 1;
    end;

    local procedure Spoil(Kind: Integer)
    begin
        case Kind of
            1:
                VDiv := 0;
            2:
                VMod := 0;
            3:
                VDec := 0;
            4:
                VDurDiv := 0;
            5:
                VDurInt := 0;
            6:
                VIdx := 99;
            7:
                VJson := 5;
            8:
                VMedia := 0;
            9:
                VXml := 9;
            10:
                VList := 9;
            11:
                VEvalText := 'x';
            12:
                VFormula := 'zzz';
            13:
                JVal.SetValue('abc');
            14:
                VOver := 2147483647;
            15:
                begin
                    GMiss.Init();
                    GMiss.PK := '';
                    if GMiss.Get('NONE') then;
                end;
            16:
                VFld := 999;
            17:
                VPos := 0;
            18:
                VSel := 9;
        end;
    end;
}

report 94181 "PColE Flat"
{
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(P; "Integer")
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(cDiv; 10 div VDiv) { }

            trigger OnAfterGetRecord()
            begin
                VDiv := 0;
            end;
        }
    }

    var
        VDiv: Integer;
}

report 94182 "PColE Order"
{
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(P; "Integer")
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(cSet; SetOperands()) { }
            column(cDiv; 10 div VDiv) { }
            column(cArr; GArr[VIdx]) { }

            dataitem(C; "Integer")
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(cNo; Number) { }
            }

            trigger OnAfterGetRecord()
            begin
                VDiv := 2;
                VIdx := 1;
                GArr[1] := 'one';
                if State.Kind() = 4 then begin
                    VDiv := 0;
                    VIdx := 99;
                end;
            end;
        }
    }

    var
        State: Codeunit "PColE State";
        GArr: array[3] of Text;
        VDiv, VIdx : Integer;

    local procedure SetOperands(): Text
    begin
        case State.Kind() of
            4:
                begin
                    VDiv := 2;
                    VIdx := 1;
                end;
            5:
                VDiv := 0;
            8:
                VIdx := 99;
        end;
        exit('set');
    end;
}

report 94183 "PColE Repair"
{
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(P; "Integer")
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(cArr; GArr[VIdx]) { }
            column(cDiv; 10 div VDiv) { }
            column(cJson; JArr.GetText(VJson)) { }

            dataitem(C; "Integer")
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(cNo; Number) { }

                trigger OnPreDataItem()
                begin
                    case State.Kind() of
                        2:
                            Repair();
                        3:
                            begin
                                Repair();
                                SetRange(Number, 9);
                            end;
                    end;
                end;

                trigger OnAfterGetRecord()
                begin
                    if State.Kind() in [1, 6] then
                        Repair();
                end;
            }

            trigger OnAfterGetRecord()
            begin
                VDiv := 2;
                VIdx := 1;
                GArr[1] := 'one';
                VJson := 0;
                Clear(JArr);
                JArr.Add('j0');
                case State.Kind() of
                    1, 2, 3, 7:
                        begin
                            VDiv := 0;
                            VIdx := 99;
                        end;
                    6:
                        VJson := 1;
                end;
            end;
        }
    }

    var
        State: Codeunit "PColE State";
        JArr: JsonArray;
        GArr: array[3] of Text;
        VDiv, VIdx, VJson : Integer;

    local procedure Repair()
    begin
        VDiv := 2;
        VIdx := 1;
        if State.Kind() = 6 then
            JArr.Add('j1');
    end;
}
