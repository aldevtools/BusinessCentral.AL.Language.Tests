// Objects of the round 10 cells: LT OVN Dialog Call Tests, Handler Error Tests, Empty Part Tests, Long List Tests,
// New Next To Edit Tests and the test ends of LT OVN Test End Tests.
// singleinstance-shared-on-purpose: "LT OVR Trigger Log" (91107) is where the triggers of the pages write, and a page cannot take
// a log from the test. Take() empties all of it at the start of every test (Cell Log, Data), so no test reads what another wrote.

table 91063 "LT OVR Named"
{
    fields { field(1; "No."; Code[10]) { } field(2; Name; Text[10]) { } field(3; Note; Text[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 91127 "LT OVR ActLines"
{
    PageType = ListPart;
    SourceTable = "LT OVR Line";
    ApplicationArea = All;
    layout { area(Content) { repeater(G) { field(LineNo; Rec.LineNo) { ApplicationArea = All; } field(T; Rec.T) { ApplicationArea = All; } } } }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Trg.Add('act' + Format(Rec.LineNo));
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Trg.Add('upd' + Format(Rec.LineNo));
                    CurrPage.Update();
                end;
            }
        }
    }

    var
        Trg: Codeunit "LT OVR Trigger Log";
}

page 91128 "LT OVR ActCD"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVR ActLines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } } }
}

page 91129 "LT OVR LogNI"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } } }

    trigger OnFindRecord(Which: Text) Found: Boolean
    begin
        Found := Rec.Find(Which);
        Trg.Add('F' + Which + Format(Found));
    end;

    trigger OnNextRecord(Steps: Integer) Moved: Integer
    begin
        Moved := Rec.Next(Steps);
        Trg.Add('N' + Format(Steps) + '=' + Format(Moved));
    end;

    var
        Trg: Codeunit "LT OVR Trigger Log";
}

page 91130 "LT OVR LogL"
{
    PageType = List;
    SourceTable = "LT OVR Head";
    ApplicationArea = All;
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } } }

    trigger OnFindRecord(Which: Text) Found: Boolean
    begin
        Found := Rec.Find(Which);
        Trg.Add('F' + Which + Format(Found));
    end;

    trigger OnNextRecord(Steps: Integer) Moved: Integer
    begin
        Moved := Rec.Next(Steps);
        Trg.Add('N' + Format(Steps) + '=' + Format(Moved));
    end;

    var
        Trg: Codeunit "LT OVR Trigger Log";
}

page 91131 "LT OVR NmC"
{
    PageType = Card;
    SourceTable = "LT OVR Named";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } }
}

page 91132 "LT OVR NmL"
{
    PageType = List;
    SourceTable = "LT OVR Named";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } } }
}

page 91133 "LT OVR NmD"
{
    PageType = Document;
    SourceTable = "LT OVR Named";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } }
}

page 91134 "LT OVR NmCD"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT OVR Named";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } }
}

page 91135 "LT OVR NmSD"
{
    PageType = StandardDialog;
    SourceTable = "LT OVR Named";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } }
}

page 91136 "LT OVR NmW"
{
    PageType = Worksheet;
    SourceTable = "LT OVR Named";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } } }
}

page 91137 "LT OVR NmLP"
{
    PageType = ListPlus;
    SourceTable = "LT OVR Named";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { repeater(G) { field("No."; Rec."No.") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } } }
}

page 91138 "LT OVR NmNP"
{
    PageType = NavigatePage;
    SourceTable = "LT OVR Named";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Name; Rec.Name) { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } }
}

// What the triggers of a page saw; the same entry several times in a row is written once with its count.
codeunit 91107 "LT OVR Trigger Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Last: Text;
        Times: Integer;

    procedure Add(Entry: Text)
    begin
        if Entry <> Last then
            Flush();
        Last := Entry;
        Times += 1;
    end;

    procedure Take() Result: Text
    begin
        Flush();
        Result := Entries;
        Entries := '';
    end;

    local procedure Flush()
    begin
        if Times > 0 then
            Entries += Last;
        if Times > 1 then
            Entries += 'x' + Format(Times);
        if Times > 0 then
            Entries += ';';
        Last := '';
        Times := 0;
    end;
}

// The log of one cell. A step X that raises nothing writes 'X', with '{..}' when GetLastErrorText() holds an error after it and
// '[..]' when triggers ran; a step that raises writes 'X!{..}'. LEN10 stands for the length message of a Text[10] field.
codeunit 91108 "LT OVR Cell Log"
{
    var
        Assert: Codeunit Assert;
        Trg: Codeunit "LT OVR Trigger Log";
        Log: Text;

    procedure Data(Rows: Integer; LinesOfRow: Integer)
    var
        H: Record "LT OVR Head";
        L: Record "LT OVR Line";
        M: Record "LT OVR Named";
        N: Integer;
        I: Integer;
    begin
        H.DeleteAll();
        L.DeleteAll();
        M.DeleteAll();
        for N := 1 to Rows do begin
            H."No." := RowKey(N, Rows);
            H.Insert();
            M."No." := H."No.";
            if N <= 3 then
                M.Insert();
            for I := 1 to LinesOfRow do begin
                L.Doc := H."No.";
                L.LineNo := I;
                L.T := Format(N) + Format(I);
                L.Insert();
            end;
        end;
        Trg.Take();
        Log := '';
        Commit();
        ClearLastError();
    end;

    procedure RowKey(N: Integer; Rows: Integer): Code[10]
    begin
        if Rows < 10 then
            exit('H' + Format(N));
        exit('H' + PadStr('', 3 - StrLen(Format(N)), '0') + Format(N));
    end;

    procedure Add(What: Text)
    begin
        Log += What + ' ';
    end;

    // The end of a step that raised nothing. The Commit keeps what the step stored: the asserterror around it rolls back.
    procedure Done(Step: Text)
    begin
        Log += Step + LastError() + Triggers() + ' ';
        Commit();
        Error('P7OK');
    end;

    procedure After(Step: Text)
    begin
        if GetLastErrorText() <> 'P7OK' then
            Log += Step + '!' + LastError() + Triggers() + ' ';
        ClearLastError();
    end;

    procedure LastError() T: Text
    var
        I: Integer;
    begin
        T := GetLastErrorText();
        if (T = '') and (GetLastErrorCode() = '') then
            exit('');
        I := StrPos(T, 'The length of the string is ');
        if I > 0 then
            T := CopyStr(T, 1, I - 1) + 'LEN' + DelChr(CopyStr(T, StrPos(T, 'less than or equal to ') + 22, 2), '=', ' ');
        T := T.Replace('One or more errors occurred while closing the page.', 'ERRS');
        if StrPos(T, ', Id = ') > 0 then
            T := CopyStr(T, 1, StrPos(T, ', Id = ') - 1);
        T := '{' + GetLastErrorCode() + '|' + CopyStr(T, 1, 150) + '}';
    end;

    // The procedure at the top of the call stack of the last error.
    procedure Place() T: Text
    begin
        T := GetLastErrorCallStack();
        if StrPos(T, ' line ') > 0 then
            T := CopyStr(T, 1, StrPos(T, ' line ') - 1);
        T := CopyStr(T, StrPos(T, ').') + 2);
    end;

    local procedure Triggers() T: Text
    begin
        T := Trg.Take();
        if T <> '' then
            T := '[' + T + ']';
    end;

    procedure Stored(Tag: Text)
    var
        H: Record "LT OVR Head";
        L: Record "LT OVR Line";
    begin
        Log += Tag + Format(H.Count()) + ':';
        if H.Count() > 10 then
            H.SetFilter(Note, '<>%1', '');
        if H.FindSet() then
            repeat
                Log += H."No." + '(' + H.Note + ')';
            until H.Next() = 0;
        L.SetRange(Doc, 'H1');
        Log += '/' + Format(L.Count()) + ':';
        if L.FindSet() then
            repeat
                Log += Format(L.LineNo) + '(' + L.T + ')';
            until L.Next() = 0;
        Log += ' ';
    end;

    procedure StoredNamed(Tag: Text)
    var
        M: Record "LT OVR Named";
    begin
        Log += Tag + Format(M.Count()) + ':';
        if M.FindSet() then
            repeat
                Log += M."No." + '(' + M.Name + ',' + M.Note + ')';
            until M.Next() = 0;
        Log += ' ';
    end;

    procedure Finish(Expected: Text)
    begin
        if Expected = '' then
            Error('RAW <%1>', Log);
        Assert.AreEqual(Expected, Log, 'the log of the cell');
    end;
}

// Opens a page in a variable that is no local of the test method, and leaves it open with a too long entry.
codeunit 91109 "LT OVR Page Holder"
{
    var
        GlobalPage: TestPage "LT OVR FldC";

    procedure HoldInLocal()
    var
        P: TestPage "LT OVR FldC";
    begin
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
    end;

    procedure HoldInGlobal()
    begin
        GlobalPage.OpenEdit();
        GlobalPage.Note.SetValue('abcdefghijk');
    end;
}
