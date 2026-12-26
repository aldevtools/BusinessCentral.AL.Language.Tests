// al-runner issue 6924: what a nested OnValidate or a table procedure writes to xRec is in the xRec of the trigger around it
// and in the later triggers of the operation.
// Values measured on BC 28.5 only.
table 89560 "LT XSV Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Serial; Integer) { }
        field(3; Name; Text[20]) { }
        field(4; Mirror; Integer)
        {
            trigger OnValidate()
            var
        Mode: Codeunit "LT XSV Mode";
        Reader: Codeunit "LT XSV Reader";
        Other: Record "LT XSV Row";
    begin
        case Mode.What() of
            'Read': ;
            'Write': xRec.Serial := 7;
            'FindSet': if xRec.FindSet() then;
            'FindLast': if xRec.FindLast() then;
            'Next': if xRec.Next() = 0 then;
            'Get': if xRec.Get(9) then;
            'Clear': Clear(xRec);
            'Reset': xRec.Reset();
            'SetRange': xRec.SetRange(Serial, 1, 99);
            'SetKey': xRec.SetCurrentKey(Id);
            'Init': xRec.Init();
            'Assign': begin Other.Id := 5; Other.Serial := 55; Other.Name := 'O'; xRec := Other; end;
            'Copy': begin Other.Id := 5; Other.Serial := 55; Other.SetRange(Serial, 50, 60); xRec.Copy(Other); end;
            'ByVar': Reader.Change(xRec);
        end;
            end;
        }
    }
    keys { key(PK; Id) { Clustered = true; } key(ByName; Name) { } }

    procedure Act()
    var
        Mode: Codeunit "LT XSV Mode";
        Reader: Codeunit "LT XSV Reader";
        Other: Record "LT XSV Row";
    begin
        case Mode.What() of
            'Read': ;
            'Write': xRec.Serial := 7;
            'FindSet': if xRec.FindSet() then;
            'FindLast': if xRec.FindLast() then;
            'Next': if xRec.Next() = 0 then;
            'Get': if xRec.Get(9) then;
            'Clear': Clear(xRec);
            'Reset': xRec.Reset();
            'SetRange': xRec.SetRange(Serial, 1, 99);
            'SetKey': xRec.SetCurrentKey(Id);
            'Init': xRec.Init();
            'Assign': begin Other.Id := 5; Other.Serial := 55; Other.Name := 'O'; xRec := Other; end;
            'Copy': begin Other.Id := 5; Other.Serial := 55; Other.SetRange(Serial, 50, 60); xRec.Copy(Other); end;
            'ByVar': Reader.Change(xRec);
        end;
    end;

    trigger OnInsert()
    var
        Mode: Codeunit "LT XSV Mode";
    begin
        if Mode.Later('OI') then Mode.Add('OI:' + Format(xRec.Serial) + '/' + xRec.Name);
        if not Mode.At('OI') then exit;
        if Mode.Level() = 'F' then Mode.Add('b:' + Format(xRec.Serial) + '/' + xRec.Name);
        if Mode.Level() = 'V' then Mode.Add('b:' + xRec.GetFilters() + '/' + xRec.CurrentKey());
        case Mode.Via() of
            'V': Rec.Validate(Mirror, 1);
            'P': Rec.Act();
        end;
        if Mode.Level() = 'F' then Mode.Add('a:' + Format(xRec.Serial) + '/' + xRec.Name + ' R:' + Format(Rec.Serial) + '/' + Rec.Name);
        if Mode.Level() = 'V' then Mode.Add('a:' + xRec.GetFilters() + '/' + xRec.CurrentKey() + ' R:' + Rec.GetFilters() + '/' + Rec.CurrentKey());
    end;
    trigger OnModify()
    var
        Mode: Codeunit "LT XSV Mode";
    begin
        if Mode.Later('OM') then Mode.Add('OM:' + Format(xRec.Serial) + '/' + xRec.Name);
        if not Mode.At('OM') then exit;
        if Mode.Level() = 'F' then Mode.Add('b:' + Format(xRec.Serial) + '/' + xRec.Name);
        if Mode.Level() = 'V' then Mode.Add('b:' + xRec.GetFilters() + '/' + xRec.CurrentKey());
        case Mode.Via() of
            'V': Rec.Validate(Mirror, 1);
            'P': Rec.Act();
        end;
        if Mode.Level() = 'F' then Mode.Add('a:' + Format(xRec.Serial) + '/' + xRec.Name + ' R:' + Format(Rec.Serial) + '/' + Rec.Name);
        if Mode.Level() = 'V' then Mode.Add('a:' + xRec.GetFilters() + '/' + xRec.CurrentKey() + ' R:' + Rec.GetFilters() + '/' + Rec.CurrentKey());
    end;
    trigger OnDelete()
    var
        Mode: Codeunit "LT XSV Mode";
    begin
        if Mode.Later('OD') then Mode.Add('OD:' + Format(xRec.Serial) + '/' + xRec.Name);
        if not Mode.At('OD') then exit;
        if Mode.Level() = 'F' then Mode.Add('b:' + Format(xRec.Serial) + '/' + xRec.Name);
        if Mode.Level() = 'V' then Mode.Add('b:' + xRec.GetFilters() + '/' + xRec.CurrentKey());
        case Mode.Via() of
            'V': Rec.Validate(Mirror, 1);
            'P': Rec.Act();
        end;
        if Mode.Level() = 'F' then Mode.Add('a:' + Format(xRec.Serial) + '/' + xRec.Name + ' R:' + Format(Rec.Serial) + '/' + Rec.Name);
        if Mode.Level() = 'V' then Mode.Add('a:' + xRec.GetFilters() + '/' + xRec.CurrentKey() + ' R:' + Rec.GetFilters() + '/' + Rec.CurrentKey());
    end;
}
tableextension 89560 "LT XSV Row Ext" extends "LT XSV Row"
{
    fields
    {
        field(89561; "Ext Mirror"; Integer)
        {
            trigger OnValidate()
            var
        Mode: Codeunit "LT XSV Mode";
        Reader: Codeunit "LT XSV Reader";
        Other: Record "LT XSV Row";
    begin
        case Mode.What() of
            'Read': ;
            'Write': xRec.Serial := 7;
            'FindSet': if xRec.FindSet() then;
            'FindLast': if xRec.FindLast() then;
            'Next': if xRec.Next() = 0 then;
            'Get': if xRec.Get(9) then;
            'Clear': Clear(xRec);
            'Reset': xRec.Reset();
            'SetRange': xRec.SetRange(Serial, 1, 99);
            'SetKey': xRec.SetCurrentKey(Id);
            'Init': xRec.Init();
            'Assign': begin Other.Id := 5; Other.Serial := 55; Other.Name := 'O'; xRec := Other; end;
            'Copy': begin Other.Id := 5; Other.Serial := 55; Other.SetRange(Serial, 50, 60); xRec.Copy(Other); end;
            'ByVar': Reader.Change(xRec);
        end;
            end;
        }
    }
    trigger OnBeforeInsert()
    var
        Mode: Codeunit "LT XSV Mode";
    begin
        if Mode.Later('BI') then Mode.Add('BI:' + Format(xRec.Serial) + '/' + xRec.Name);
        if not Mode.At('BI') then exit;
        if Mode.Level() = 'F' then Mode.Add('b:' + Format(xRec.Serial) + '/' + xRec.Name);
        if Mode.Level() = 'V' then Mode.Add('b:' + xRec.GetFilters() + '/' + xRec.CurrentKey());
        case Mode.Via() of
            'V': Rec.Validate(Mirror, 1);
            'P': Rec.Act();
            'X': Rec.Validate("Ext Mirror", 1);
        end;
        if Mode.Level() = 'F' then Mode.Add('a:' + Format(xRec.Serial) + '/' + xRec.Name + ' R:' + Format(Rec.Serial) + '/' + Rec.Name);
        if Mode.Level() = 'V' then Mode.Add('a:' + xRec.GetFilters() + '/' + xRec.CurrentKey() + ' R:' + Rec.GetFilters() + '/' + Rec.CurrentKey());
    end;
    trigger OnAfterInsert()
    var
        Mode: Codeunit "LT XSV Mode";
    begin
        if Mode.Later('AI') then Mode.Add('AI:' + Format(xRec.Serial) + '/' + xRec.Name);
        if not Mode.At('AI') then exit;
        if Mode.Level() = 'F' then Mode.Add('b:' + Format(xRec.Serial) + '/' + xRec.Name);
        if Mode.Level() = 'V' then Mode.Add('b:' + xRec.GetFilters() + '/' + xRec.CurrentKey());
        case Mode.Via() of
            'V': Rec.Validate(Mirror, 1);
            'P': Rec.Act();
            'X': Rec.Validate("Ext Mirror", 1);
        end;
        if Mode.Level() = 'F' then Mode.Add('a:' + Format(xRec.Serial) + '/' + xRec.Name + ' R:' + Format(Rec.Serial) + '/' + Rec.Name);
        if Mode.Level() = 'V' then Mode.Add('a:' + xRec.GetFilters() + '/' + xRec.CurrentKey() + ' R:' + Rec.GetFilters() + '/' + Rec.CurrentKey());
    end;
    trigger OnBeforeModify()
    var
        Mode: Codeunit "LT XSV Mode";
    begin
        if Mode.Later('BM') then Mode.Add('BM:' + Format(xRec.Serial) + '/' + xRec.Name);
        if not Mode.At('BM') then exit;
        if Mode.Level() = 'F' then Mode.Add('b:' + Format(xRec.Serial) + '/' + xRec.Name);
        if Mode.Level() = 'V' then Mode.Add('b:' + xRec.GetFilters() + '/' + xRec.CurrentKey());
        case Mode.Via() of
            'V': Rec.Validate(Mirror, 1);
            'P': Rec.Act();
            'X': Rec.Validate("Ext Mirror", 1);
        end;
        if Mode.Level() = 'F' then Mode.Add('a:' + Format(xRec.Serial) + '/' + xRec.Name + ' R:' + Format(Rec.Serial) + '/' + Rec.Name);
        if Mode.Level() = 'V' then Mode.Add('a:' + xRec.GetFilters() + '/' + xRec.CurrentKey() + ' R:' + Rec.GetFilters() + '/' + Rec.CurrentKey());
    end;
    trigger OnBeforeDelete()
    var
        Mode: Codeunit "LT XSV Mode";
    begin
        if Mode.Later('BD') then Mode.Add('BD:' + Format(xRec.Serial) + '/' + xRec.Name);
        if not Mode.At('BD') then exit;
        if Mode.Level() = 'F' then Mode.Add('b:' + Format(xRec.Serial) + '/' + xRec.Name);
        if Mode.Level() = 'V' then Mode.Add('b:' + xRec.GetFilters() + '/' + xRec.CurrentKey());
        case Mode.Via() of
            'V': Rec.Validate(Mirror, 1);
            'P': Rec.Act();
            'X': Rec.Validate("Ext Mirror", 1);
        end;
        if Mode.Level() = 'F' then Mode.Add('a:' + Format(xRec.Serial) + '/' + xRec.Name + ' R:' + Format(Rec.Serial) + '/' + Rec.Name);
        if Mode.Level() = 'V' then Mode.Add('a:' + xRec.GetFilters() + '/' + xRec.CurrentKey() + ' R:' + Rec.GetFilters() + '/' + Rec.CurrentKey());
    end;
    trigger OnAfterDelete()
    var
        Mode: Codeunit "LT XSV Mode";
    begin
        if Mode.Later('AD') then Mode.Add('AD:' + Format(xRec.Serial) + '/' + xRec.Name);
        if not Mode.At('AD') then exit;
        if Mode.Level() = 'F' then Mode.Add('b:' + Format(xRec.Serial) + '/' + xRec.Name);
        if Mode.Level() = 'V' then Mode.Add('b:' + xRec.GetFilters() + '/' + xRec.CurrentKey());
        case Mode.Via() of
            'V': Rec.Validate(Mirror, 1);
            'P': Rec.Act();
            'X': Rec.Validate("Ext Mirror", 1);
        end;
        if Mode.Level() = 'F' then Mode.Add('a:' + Format(xRec.Serial) + '/' + xRec.Name + ' R:' + Format(Rec.Serial) + '/' + Rec.Name);
        if Mode.Level() = 'V' then Mode.Add('a:' + xRec.GetFilters() + '/' + xRec.CurrentKey() + ' R:' + Rec.GetFilters() + '/' + Rec.CurrentKey());
    end;
}
codeunit 89560 "LT XSV Mode"
{
    SingleInstance = true;
    var W, A, V, L, S : Text;
    Passed: Boolean;
    procedure Start(NewW: Text; NewV: Text; NewA: Text; NewL: Text) begin W := NewW; V := NewV; A := NewA; L := NewL; S := ''; Passed := false; end;
    procedure At(Here: Text): Boolean begin if W = Here then Passed := true; exit(W = Here); end;
    procedure Later(Here: Text): Boolean begin exit((L = 'L') and Passed and (Here <> W)); end;
    procedure What(): Text begin exit(A); end;
    procedure Via(): Text begin exit(V); end;
    procedure Level(): Text begin exit(L); end;
    procedure Add(T: Text) begin S += T + ';'; end;
    procedure Result(): Text begin exit(S); end;
}
codeunit 89561 "LT XSV Reader"
{
    procedure Change(var R: Record "LT XSV Row") begin R.Serial := 77; end;
}
codeunit 89562 "LT XSV Lib"
{
    procedure Go(Where: Text; Via: Text; What: Text; Level: Text; Expected: Text)
    var
        Row: Record "LT XSV Row";
        Mode: Codeunit "LT XSV Mode";
        Assert: Codeunit Assert;
    begin
        Mode.Start('', '', '', '');
        Row.DeleteAll();
        Row.Id := 8; Row.Serial := 41; Row.Name := 'A'; Row.Insert();
        Row.Id := 9; Row.Serial := 45; Row.Name := 'OLD'; Row.Insert();
        Clear(Row);
        Row.Id := 1; Row.Serial := 42; Row.Name := 'M';
        if CopyStr(Where, 2, 1) <> 'I' then Row.Insert();
        Row.SetRange(Serial, 40, 50);
        Row.SetCurrentKey(Name);
        Row.Serial := 43;
        Mode.Start(Where, Via, What, Level);
        case CopyStr(Where, 2, 1) of
            'I': Row.Insert(true);
            'M': Row.Modify(true);
            'D': Row.Delete(true);
        end;
        Mode.Add('S:' + Format(Row.Serial));
        asserterror Error('GOT ' + Mode.Result());
        Assert.AreEqual(Expected, GetLastErrorText(), Where + ' ' + Via + ' ' + What + ' ' + Level);
    end;
}
