// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Objects of PColTests.al.
// "PCol Tree" records in every trigger: the column sources of the parent data item change in each one, so a column value
// names the last trigger that ran before the column was read. The trigger order is recorded in "PCol Log".

table 94175"PCol Row"
{
    fields
    {
        field(1; PK; Integer) { }
        field(2; Own; Text[30]) { }
        field(3; OwnBlob; Blob) { }
    }
    keys
    {
        key(K; PK) { Clustered = true; }
    }
}

table 94176"PCol Src"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; B; Blob) { }
        field(3; M; Media) { }
    }
    keys
    {
        key(K; PK) { Clustered = true; }
    }
}

codeunit 94175"PCol Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;
}

report 94175"PCol Tree"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; "PCol Row")
        {
            DataItemTableView = sorting(PK);
            column(cInt; GInt) { }
            column(cText; GText) { }
            column(cOwn; Own) { }
            column(cFn; Tick()) { }

            dataitem(C; "Integer")
            {
                DataItemTableView = sorting(Number);
                column(cNo; Number) { }
                column(cAtC; GText) { }

                dataitem(G; "Integer")
                {
                    DataItemTableView = sorting(Number);
                    column(gNo; Number) { }

                    trigger OnPreDataItem()
                    begin
                        SetRange(Number, 1, GRows);
                        Stamp('GPre');
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        Stamp('G' + Format(Number));
                    end;

                    trigger OnPostDataItem()
                    begin
                        Stamp('GPost');
                    end;
                }

                trigger OnPreDataItem()
                begin
                    SetRange(Number, 1, CRows);
                    Stamp('CPre');
                    if BreakPre then
                        CurrReport.Break();
                end;

                trigger OnAfterGetRecord()
                begin
                    Stamp('C' + Format(Number));
                    if Number in [SkipFrom .. SkipTo] then
                        CurrReport.Skip();
                    if Number = BreakAt then
                        CurrReport.Break();
                end;

                trigger OnPostDataItem()
                begin
                    Stamp('CPost');
                end;
            }
            dataitem(S; "Integer")
            {
                DataItemTableView = sorting(Number);
                column(sNo; Number) { }

                trigger OnPreDataItem()
                begin
                    SetRange(Number, 1, SRows);
                    Stamp('SPre');
                end;

                trigger OnAfterGetRecord()
                begin
                    Stamp('S' + Format(Number));
                end;

                trigger OnPostDataItem()
                begin
                    Stamp('SPost');
                end;
            }

            trigger OnPreDataItem()
            begin
                Stamp('PPre');
            end;

            trigger OnAfterGetRecord()
            begin
                Stamp('P' + Format(PK));
            end;

            trigger OnPostDataItem()
            begin
                Stamp('PPost');
            end;
        }
    }

    var
        PColLog: Codeunit "PCol Log";
        GText: Text;
        GInt: Integer;
        Calls: Integer;
        CRows: Integer;
        GRows: Integer;
        SRows: Integer;
        SkipFrom: Integer;
        SkipTo: Integer;
        BreakAt: Integer;
        BreakPre: Boolean;

    procedure Setup(NewC: Integer; NewG: Integer; NewS: Integer; NewSkipFrom: Integer; NewSkipTo: Integer; NewBreakAt: Integer; NewBreakPre: Boolean)
    begin
        CRows := NewC;
        GRows := NewG;
        SRows := NewS;
        SkipFrom := NewSkipFrom;
        SkipTo := NewSkipTo;
        BreakAt := NewBreakAt;
        BreakPre := NewBreakPre;
    end;

    local procedure Tick(): Text
    begin
        Calls += 1;
        PColLog.Add('[fn' + Format(Calls) + '@' + GText + ']');
        exit(Format(Calls) + '@' + GText);
    end;

    local procedure Stamp(Tag: Text)
    begin
        PColLog.Add(Tag);
        GText := Tag;
        GInt += 1;
        P.Own := CopyStr(Tag, 1, MaxStrLen(P.Own));
    end;
}

report 94176"PCol Blob Tree"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; "PCol Row")
        {
            DataItemTableView = sorting(PK);
            column(cBlob; GRec.B) { }
            column(cMedia; GMed.M) { }
            column(cOwnBlob; OwnBlob) { }

            dataitem(C; "Integer")
            {
                DataItemTableView = sorting(Number);
                column(cNo; Number) { }

                dataitem(G; "Integer")
                {
                    DataItemTableView = sorting(Number);
                    column(gNo; Number) { }

                    trigger OnPreDataItem()
                    begin
                        SetRange(Number, 1, 0);
                        Stamp('GPre');
                    end;

                    trigger OnPostDataItem()
                    begin
                        Stamp('GPost');
                    end;
                }

                trigger OnPreDataItem()
                begin
                    SetRange(Number, 1, CRows);
                    Stamp('CPre');
                end;

                trigger OnAfterGetRecord()
                begin
                    Stamp('C' + Format(Number));
                end;

                trigger OnPostDataItem()
                begin
                    Stamp('CPost');
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Stamp('P' + Format(PK));
            end;
        }
    }

    var
        GRec: Record "PCol Src";
        GMed: Record "PCol Src";
        CRows: Integer;

    procedure Setup(NewC: Integer)
    begin
        CRows := NewC;
    end;

    local procedure Stamp(Tag: Text)
    var
        OutS: OutStream;
    begin
        Clear(GRec.B);
        GRec.B.CreateOutStream(OutS);
        OutS.WriteText(Tag);
        if CopyStr(Tag, 1, 1) = 'P' then
            GMed.Get('A')
        else
            GMed.Get('B');
        Clear(P.OwnBlob);
        P.OwnBlob.CreateOutStream(OutS);
        OutS.WriteText(Tag);
    end;
}

report 94177"PCol Only If Detail"
{
    UsageCategory = None;

    dataset
    {
        dataitem(P; "Integer")
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            PrintOnlyIfDetail = true;
            column(cText; GText) { }
            column(cFn; Tick()) { }

            dataitem(C; "Integer")
            {
                DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
                column(cNo; Number) { }

                trigger OnPreDataItem()
                begin
                    GText := 'CPre';
                end;

                trigger OnAfterGetRecord()
                begin
                    GText := 'C' + Format(Number);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                GText := 'P';
            end;
        }
    }

    var
        GText: Text;
        Calls: Integer;

    local procedure Tick(): Text
    begin
        Calls += 1;
        exit(Format(Calls) + '@' + GText);
    end;
}

report 94178"PCol Copied Blob"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Header; "Integer")
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(CompanyPicture; Dummy.B) { }
            column(SrcDirect; Src.B) { }

            dataitem(Line; "Integer")
            {
                DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
                column(LineNo; Number) { }
                column(LinePicture; Dummy.B) { }

                trigger OnPreDataItem()
                begin
                    First := false;
                    Dummy.B := Src.B;
                end;

                trigger OnAfterGetRecord()
                begin
                    if First then
                        Clear(Dummy.B);
                    First := true;
                end;
            }
        }
    }

    trigger OnInitReport()
    begin
        Src.SetAutoCalcFields(B);
        if Src.Get('A') then;
    end;

    var
        Src: Record "PCol Src";
        Dummy: Record "PCol Src";
        First: Boolean;
}

// The objects below serve the tests on ClearAll, Clear, Media content and errors. Mode selects what the child triggers
// and the column function do; it is held here because ClearAll in the report clears the report's own globals.
table 94177 "PCol Trace Row"
{
    fields
    {
        field(1; PK; Code[10]) { }
    }
    keys
    {
        key(K; PK) { Clustered = true; }
    }
}

codeunit 94177 "PCol Trace"
{
    SingleInstance = true;

    var
        Text: Text;
        CurrentMode: Integer;

    procedure Start(NewMode: Integer)
    begin
        CurrentMode := NewMode;
        Text := '';
    end;

    procedure Mode(): Integer
    begin
        exit(CurrentMode);
    end;

    procedure Add(Part: Text)
    begin
        Text += Part + ',';
    end;

    procedure Get(): Text
    begin
        exit(Text);
    end;
}

report 94179 "PCol Errors"
{
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(P; "Integer")
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(cText; GText) { }
            column(cRec; GRec.PK) { }
            column(cMedia; GMedia.M) { }
            column(cArr; GArr[GIdx + 1]) { }
            column(cDiv; 10 div GDiv) { }
            column(cFn; Fn()) { }

            dataitem(C; "Integer")
            {
                DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
                column(cNo; Number) { }

                trigger OnPreDataItem()
                begin
                    Trace.Add('CPre');
                    case Trace.Mode() of
                        1:
                            ClearAll();
                        6:
                            SetRange(Number, 9);
                        4:
                            begin
                                Clear(GText);
                                Clear(GRec);
                            end;
                    end;
                end;

                trigger OnAfterGetRecord()
                var
                    InS: InStream;
                    OutS: OutStream;
                begin
                    Trace.Add('C' + Format(Number));
                    case Trace.Mode() of
                        2:
                            ClearAll();
                        5:
                            begin
                                Clear(GText);
                                Clear(GRec);
                            end;
                        11:
                            begin
                                GBlob.B.CreateOutStream(OutS);
                                OutS.WriteText('PICT');
                                GBlob.B.CreateInStream(InS);
                                GMedia.M.ImportStream(InS, 'x');
                            end;
                        13:
                            GIdx := 99;
                        14:
                            GDiv := 0;
                        21, 23:
                            Error('CHILD');
                    end;
                end;

                trigger OnPostDataItem()
                begin
                    Trace.Add('CPost');
                    case Trace.Mode() of
                        6:
                            begin
                                Clear(GText);
                                Clear(GRec);
                            end;
                    end;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                Trace.Add('P');
                GText := 'own';
                GRec.PK := 'REC';
                GArr[1] := 'one';
                GIdx := 0;
                GDiv := 1;
            end;

            trigger OnPostDataItem()
            begin
                Trace.Add('PPost');
            end;
        }
    }

    trigger OnPostReport()
    begin
        Trace.Add('PostReport');
    end;

    var
        Trace: Codeunit "PCol Trace";
        GRec: Record "PCol Src" temporary;
        GMedia: Record "PCol Src" temporary;
        GBlob: Record "PCol Src" temporary;
        GText: Text;
        GArr: array[3] of Text;
        GIdx: Integer;
        GDiv: Integer;

    local procedure Fn(): Text
    var
        Row: Record "PCol Trace Row";
    begin
        Trace.Add('Fn(' + GText + ')');
        if Trace.Mode() = 23 then begin
            Row.PK := 'COL';
            Row.Insert();
            Commit();
        end;
        if Trace.Mode() in [21, 22] then
            Error('COLUMN');
        exit('fn:' + GText);
    end;
}
