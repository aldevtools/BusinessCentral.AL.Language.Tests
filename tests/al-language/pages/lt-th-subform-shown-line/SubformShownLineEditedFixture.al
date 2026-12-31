// Fixtures of SubformShownLineEditedTests.al: a linked ListPart and a host action on an edited host.
// Part pages: R OnAfterGetRecord, C OnAfterGetCurrRecord, B both, N neither.
// Host kinds (all Document but K, a Card): R C B N hold no host row trigger and are named by their part; H both row
//   triggers; K OnAfterGetCurrRecord; G OnAfterGetRecord with part B; L OnAfterGetRecord, and OnModifyRecord changes the
//   link; X OnFindRecord; Y OnNextRecord; W Find, Next and OnAfterGetRecord; V Find, Next and OnAfterGetCurrRecord;
//   T Find and Next with part B; F Find and Next.
// Trace: r/c part OnAfterGetRecord/OnAfterGetCurrRecord (+ line), H/K the same of the host, M host OnModifyRecord,
//   A/E action start and end.

codeunit 88300 "LT SL E Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Mode: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries.Trim();
        Entries := '';
    end;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure GetMode(): Text
    begin
        exit(Mode);
    end;
}

codeunit 88301 "LT SL E Do"
{
    var
        Log: Codeunit "LT SL E Log";

    // 0 = go on, 1 = Update(false), 2 = Update(true)
    procedure Act(): Integer
    begin
        Log.Add('A');
        case Log.GetMode() of
            'f':
                exit(1);
            't':
                exit(2);
            'e':
                Error('boom');
            'q':
                Error('');
        end;
        exit(0);
    end;
}

table 88300 "LT SL E Doc"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Descr; Text[30]) { }
        field(3; "Link No."; Code[10]) { }
    }
    keys { key(PK; "No.") { } }
}

table 88301 "LT SL E Line"
{
    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Doc No."; Code[10]) { }
    }
    keys { key(PK; "Line No.") { } }
}

page 88300 "LT SL E Part R"
{
    PageType = ListPart;
    SourceTable = "LT SL E Line";
    layout { area(Content) { repeater(G) { field("Line No."; Rec."Line No.") { ApplicationArea = All; } } } }

    trigger OnAfterGetRecord()
    begin
        Log.Add('r' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "LT SL E Log";
}

page 88301 "LT SL E Part C"
{
    PageType = ListPart;
    SourceTable = "LT SL E Line";
    layout { area(Content) { repeater(G) { field("Line No."; Rec."Line No.") { ApplicationArea = All; } } } }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "LT SL E Log";
}

page 88302 "LT SL E Part B"
{
    PageType = ListPart;
    SourceTable = "LT SL E Line";
    layout { area(Content) { repeater(G) { field("Line No."; Rec."Line No.") { ApplicationArea = All; } } } }

    trigger OnAfterGetRecord()
    begin
        Log.Add('r' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "LT SL E Log";
}

page 88303 "LT SL E Part N"
{
    PageType = ListPart;
    SourceTable = "LT SL E Line";
    layout { area(Content) { repeater(G) { field("Line No."; Rec."Line No.") { ApplicationArea = All; } } } }
}

page 88304 "LT SL E Host R"
{
    PageType = Document;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part R") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('A');
                    case Log.GetMode() of
                        'f':
                            CurrPage.Update(false);
                        't':
                            CurrPage.Update(true);
                        'e':
                            Error('boom');
                        'q':
                            Error('');
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    var
        Log: Codeunit "LT SL E Log";
}

page 88305 "LT SL E Host C"
{
    PageType = Document;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part C") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('A');
                    case Log.GetMode() of
                        'f':
                            CurrPage.Update(false);
                        't':
                            CurrPage.Update(true);
                        'e':
                            Error('boom');
                        'q':
                            Error('');
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    var
        Log: Codeunit "LT SL E Log";
}

page 88306 "LT SL E Host B"
{
    PageType = Document;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part B") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('A');
                    case Log.GetMode() of
                        'f':
                            CurrPage.Update(false);
                        't':
                            CurrPage.Update(true);
                        'e':
                            Error('boom');
                        'q':
                            Error('');
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    var
        Log: Codeunit "LT SL E Log";
}

page 88307 "LT SL E Host N"
{
    PageType = Document;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part N") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('A');
                    case Log.GetMode() of
                        'f':
                            CurrPage.Update(false);
                        't':
                            CurrPage.Update(true);
                        'e':
                            Error('boom');
                        'q':
                            Error('');
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    var
        Log: Codeunit "LT SL E Log";
}

page 88308 "LT SL E Host H"
{
    PageType = Document;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part R") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('A');
                    case Log.GetMode() of
                        'f':
                            CurrPage.Update(false);
                        't':
                            CurrPage.Update(true);
                        'e':
                            Error('boom');
                        'q':
                            Error('');
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('K');
    end;

    var
        Log: Codeunit "LT SL E Log";
}

page 88309 "LT SL E Host K"
{
    PageType = Card;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part R") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Does.Act() of
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('K');
    end;

    var
        Log: Codeunit "LT SL E Log";
        Does: Codeunit "LT SL E Do";
}

page 88310 "LT SL E Host F"
{
    PageType = Document;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part R") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Does.Act() of
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Rec.Next(Steps));
    end;

    var
        Log: Codeunit "LT SL E Log";
        Does: Codeunit "LT SL E Do";
}

page 88311 "LT SL E Host G"
{
    PageType = Document;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part B") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Does.Act() of
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H');
    end;

    var
        Log: Codeunit "LT SL E Log";
        Does: Codeunit "LT SL E Do";
}

page 88312 "LT SL E Host L"
{
    PageType = Document;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part R") { ApplicationArea = All; SubPageLink = "Doc No." = field("Link No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Does.Act() of
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('H');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M');
        Rec."Link No." := 'D2';
        exit(true);
    end;

    var
        Log: Codeunit "LT SL E Log";
        Does: Codeunit "LT SL E Do";
}

page 88313 "LT SL E Host X"
{
    PageType = Document;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part R") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Does.Act() of
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    var
        Log: Codeunit "LT SL E Log";
        Does: Codeunit "LT SL E Do";
}

page 88314 "LT SL E Host Y"
{
    PageType = Document;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part R") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Does.Act() of
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Rec.Next(Steps));
    end;

    var
        Log: Codeunit "LT SL E Log";
        Does: Codeunit "LT SL E Do";
}

page 88315 "LT SL E Host W"
{
    PageType = Document;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part R") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Does.Act() of
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('H');
    end;

    var
        Log: Codeunit "LT SL E Log";
        Does: Codeunit "LT SL E Do";
}

page 88316 "LT SL E Host V"
{
    PageType = Document;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part R") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Does.Act() of
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('K');
    end;

    var
        Log: Codeunit "LT SL E Log";
        Does: Codeunit "LT SL E Do";
}

page 88317 "LT SL E Host T"
{
    PageType = Document;
    SourceTable = "LT SL E Doc";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Descr; Rec.Descr) { ApplicationArea = All; }
            part(Lines; "LT SL E Part B") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case Does.Act() of
                        1:
                            CurrPage.Update(false);
                        2:
                            CurrPage.Update(true);
                    end;
                    Log.Add('E');
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Rec.Next(Steps));
    end;

    var
        Log: Codeunit "LT SL E Log";
        Does: Codeunit "LT SL E Do";
}

// Plays one order of steps on one host page and returns per step `<trigger log>=><line>`.
// Steps: g part line 3, s action without a call, m action in the mode under test, d edit, 1 edit to empty, + host Next,
// - host Previous.
codeunit 88302 "LT SL E Driver"
{
    var
        Log: Codeunit "LT SL E Log";
        HR: TestPage "LT SL E Host R";
        HC: TestPage "LT SL E Host C";
        HB: TestPage "LT SL E Host B";
        HN: TestPage "LT SL E Host N";
        HH: TestPage "LT SL E Host H";
        HK: TestPage "LT SL E Host K";
        HF: TestPage "LT SL E Host F";
        HG: TestPage "LT SL E Host G";
        HL: TestPage "LT SL E Host L";
        HX: TestPage "LT SL E Host X";
        HY: TestPage "LT SL E Host Y";
        HW: TestPage "LT SL E Host W";
        HV: TestPage "LT SL E Host V";
        HT: TestPage "LT SL E Host T";
        Kind: Text;
        Value: Text;
        Edits: Integer;

    // OneDoc: the database part of the result names D1 alone.
    procedure Run(NewKind: Text; Steps: Text; Mode: Text; OneDoc: Boolean) Obs: Text
    var
        Doc: Record "LT SL E Doc";
        I: Integer;
    begin
        Kind := NewKind;
        Initialize();
        Play('o');
        Log.Take();
        for I := 1 to StrLen(Steps) do begin
            case Steps[I] of
                's':
                    Log.SetMode('n');
                'm':
                    Log.SetMode(Mode);
                'd':
                    begin
                        Edits += 1;
                        Value := 'x' + Format(Edits);
                    end;
                '1':
                    Value := '';
            end;
            if (Steps[I] = 'm') and (Mode = 'e') then
                asserterror Play('a')
            else
                Play(ConvertStr(Format(Steps[I]), 'sm1', 'aad'));
            Obs += ' | ' + Format(Steps[I]) + ':' + Log.Take() + '=>' + Line();
        end;
        Play('c');
        Obs += ' | x:' + Log.Take();
        Doc.Get('D1');
        Obs += ' db ' + Doc.Descr;
        if not OneDoc then begin
            Doc.Get('D2');
            Obs += '/' + Doc.Descr;
        end;
    end;

    local procedure Play(Step: Text)
    begin
        case Kind + Step of
            'Ro':
                begin
                    HR.OpenEdit();
                    HR.GoToKey('D1');
                end;
            'Rg':
                HR.Lines.GoToKey(3);
            'Ra':
                HR.Act.Invoke();
            'Rd':
                HR.Descr.SetValue(Value);
            'R+':
                HR.Next();
            'R-':
                HR.Previous();
            'Rc':
                HR.Close();
            'Co':
                begin
                    HC.OpenEdit();
                    HC.GoToKey('D1');
                end;
            'Cg':
                HC.Lines.GoToKey(3);
            'Ca':
                HC.Act.Invoke();
            'Cd':
                HC.Descr.SetValue(Value);
            'C+':
                HC.Next();
            'C-':
                HC.Previous();
            'Cc':
                HC.Close();
            'Bo':
                begin
                    HB.OpenEdit();
                    HB.GoToKey('D1');
                end;
            'Bg':
                HB.Lines.GoToKey(3);
            'Ba':
                HB.Act.Invoke();
            'Bd':
                HB.Descr.SetValue(Value);
            'B+':
                HB.Next();
            'B-':
                HB.Previous();
            'Bc':
                HB.Close();
            'No':
                begin
                    HN.OpenEdit();
                    HN.GoToKey('D1');
                end;
            'Ng':
                HN.Lines.GoToKey(3);
            'Na':
                HN.Act.Invoke();
            'Nd':
                HN.Descr.SetValue(Value);
            'N+':
                HN.Next();
            'N-':
                HN.Previous();
            'Nc':
                HN.Close();
            'Ho':
                begin
                    HH.OpenEdit();
                    HH.GoToKey('D1');
                end;
            'Hg':
                HH.Lines.GoToKey(3);
            'Ha':
                HH.Act.Invoke();
            'Hd':
                HH.Descr.SetValue(Value);
            'H+':
                HH.Next();
            'H-':
                HH.Previous();
            'Hc':
                HH.Close();
            'Ko':
                begin
                    HK.OpenEdit();
                    HK.GoToKey('D1');
                end;
            'Kg':
                HK.Lines.GoToKey(3);
            'Ka':
                HK.Act.Invoke();
            'Kd':
                HK.Descr.SetValue(Value);
            'K+':
                HK.Next();
            'K-':
                HK.Previous();
            'Kc':
                HK.Close();
            'Fo':
                begin
                    HF.OpenEdit();
                    HF.GoToKey('D1');
                end;
            'Fg':
                HF.Lines.GoToKey(3);
            'Fa':
                HF.Act.Invoke();
            'Fd':
                HF.Descr.SetValue(Value);
            'F+':
                HF.Next();
            'F-':
                HF.Previous();
            'Fc':
                HF.Close();
            'Go':
                begin
                    HG.OpenEdit();
                    HG.GoToKey('D1');
                end;
            'Gg':
                HG.Lines.GoToKey(3);
            'Ga':
                HG.Act.Invoke();
            'Gd':
                HG.Descr.SetValue(Value);
            'G+':
                HG.Next();
            'G-':
                HG.Previous();
            'Gc':
                HG.Close();
            'Lo':
                begin
                    HL.OpenEdit();
                    HL.GoToKey('D1');
                end;
            'Lg':
                HL.Lines.GoToKey(3);
            'La':
                HL.Act.Invoke();
            'Ld':
                HL.Descr.SetValue(Value);
            'L+':
                HL.Next();
            'L-':
                HL.Previous();
            'Lc':
                HL.Close();
            'Xo':
                begin
                    HX.OpenEdit();
                    HX.GoToKey('D1');
                end;
            'Xg':
                HX.Lines.GoToKey(3);
            'Xa':
                HX.Act.Invoke();
            'Xd':
                HX.Descr.SetValue(Value);
            'X+':
                HX.Next();
            'X-':
                HX.Previous();
            'Xc':
                HX.Close();
            'Yo':
                begin
                    HY.OpenEdit();
                    HY.GoToKey('D1');
                end;
            'Yg':
                HY.Lines.GoToKey(3);
            'Ya':
                HY.Act.Invoke();
            'Yd':
                HY.Descr.SetValue(Value);
            'Y+':
                HY.Next();
            'Y-':
                HY.Previous();
            'Yc':
                HY.Close();
            'Wo':
                begin
                    HW.OpenEdit();
                    HW.GoToKey('D1');
                end;
            'Wg':
                HW.Lines.GoToKey(3);
            'Wa':
                HW.Act.Invoke();
            'Wd':
                HW.Descr.SetValue(Value);
            'W+':
                HW.Next();
            'W-':
                HW.Previous();
            'Wc':
                HW.Close();
            'Vo':
                begin
                    HV.OpenEdit();
                    HV.GoToKey('D1');
                end;
            'Vg':
                HV.Lines.GoToKey(3);
            'Va':
                HV.Act.Invoke();
            'Vd':
                HV.Descr.SetValue(Value);
            'V+':
                HV.Next();
            'V-':
                HV.Previous();
            'Vc':
                HV.Close();
            'To':
                begin
                    HT.OpenEdit();
                    HT.GoToKey('D1');
                end;
            'Tg':
                HT.Lines.GoToKey(3);
            'Ta':
                HT.Act.Invoke();
            'Td':
                HT.Descr.SetValue(Value);
            'T+':
                HT.Next();
            'T-':
                HT.Previous();
            'Tc':
                HT.Close();
        end;
    end;

    local procedure Line(): Text
    begin
        case Kind of
            'R':
                exit(HR.Lines."Line No.".Value());
            'C':
                exit(HC.Lines."Line No.".Value());
            'B':
                exit(HB.Lines."Line No.".Value());
            'N':
                exit(HN.Lines."Line No.".Value());
            'H':
                exit(HH.Lines."Line No.".Value());
            'K':
                exit(HK.Lines."Line No.".Value());
            'F':
                exit(HF.Lines."Line No.".Value());
            'G':
                exit(HG.Lines."Line No.".Value());
            'L':
                exit(HL.Lines."Line No.".Value());
            'X':
                exit(HX.Lines."Line No.".Value());
            'Y':
                exit(HY.Lines."Line No.".Value());
            'W':
                exit(HW.Lines."Line No.".Value());
            'V':
                exit(HV.Lines."Line No.".Value());
            'T':
                exit(HT.Lines."Line No.".Value());
        end;
    end;

    // D1 has 1, 3, 5 and D2 has 2, 4, 6.
    local procedure Initialize()
    var
        Doc: Record "LT SL E Doc";
        DocLine: Record "LT SL E Line";
        I: Integer;
    begin
        Doc.DeleteAll();
        DocLine.DeleteAll();
        Doc."No." := 'D1';
        Doc."Link No." := 'D1';
        Doc.Insert();
        Doc."No." := 'D2';
        Doc."Link No." := 'D2';
        Doc.Insert();
        for I := 1 to 6 do begin
            DocLine."Line No." := I;
            if I mod 2 = 1 then
                DocLine."Doc No." := 'D1'
            else
                DocLine."Doc No." := 'D2';
            DocLine.Insert();
        end;
        Commit();
        Log.SetMode('n');
        Log.Take();
    end;
}
