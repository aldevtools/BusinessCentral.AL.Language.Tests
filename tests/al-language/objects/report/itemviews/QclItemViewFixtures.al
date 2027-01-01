// Reports, tables and log codeunit of QCL Item View Tests.
table 99878 "QCL VI Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }
}

codeunit 99774 "QCL VI State"
{
    SingleInstance = true;

    var
        Trace: Text;
        PlaceText: Text;
        Close: Boolean;
        Used: Boolean;

    procedure Start(NewPlace: Text; NewClose: Boolean)
    begin
        PlaceText := NewPlace;
        Close := NewClose;
        Used := false;
        Trace := '';
    end;

    procedure IsAt(Place: Text): Boolean
    begin
        if Used or (Place <> PlaceText) then
            exit(false);
        Used := true;
        exit(true);
    end;

    procedure Closes(): Boolean
    begin
        exit(Close);
    end;

    procedure Log(Line: Text)
    begin
        Trace += Line + ';';
    end;

    procedure Seen(Name: Text; var Row: Record "QCL VI Row")
    var
        View: Text;
    begin
        if Row.CurrentKey() <> 'Id' then
            View += 'K';
        if Row.GetFilters() <> '' then
            View += 'F';
        if View = '' then
            View := '-';
        Log(Name + View);
    end;

    procedure Change(var Row: Record "QCL VI Row")
    begin
        Row.SetCurrentKey(Name);
        Row.SetFilter(Name, '<>Z');
    end;

    procedure GetTrace(): Text
    begin
        exit(Trace);
    end;
}

report 99761 "QCL VI Items"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(A; "QCL VI Row")
        {
            trigger OnPreDataItem()
            begin
                State.Seen('A', A);
                Changes('a-pre');
            end;

            trigger OnAfterGetRecord()
            begin
                Changes('a-row');
            end;

            trigger OnPostDataItem()
            begin
                Changes('a-post');
            end;
        }
        dataitem(B; "QCL VI Row")
        {
            DataItemTableView = sorting(Id);

            dataitem(BN; "QCL VI Row")
            {
                DataItemLink = Id = field(Id);

                dataitem(BNN; "QCL VI Row")
                {
                    DataItemLink = Id = field(Id);

                    trigger OnPreDataItem()
                    begin
                        State.Seen('BNN', BNN);
                    end;
                }

                trigger OnPreDataItem()
                begin
                    State.Seen('BN', BN);
                    Changes('bn-pre');
                end;

                trigger OnPostDataItem()
                begin
                    Changes('bn-post');
                end;
            }
            dataitem(BT; "QCL VI Row")
            {
                DataItemTableView = sorting(Id) where(Id = filter(> 0));

                trigger OnPreDataItem()
                begin
                    State.Seen('BT', BT);
                end;
            }

            trigger OnPreDataItem()
            begin
                State.Seen('B', B);
                Changes('b-pre');
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log('b' + Format(B.Id));
                Changes('b-row');
            end;

            trigger OnPostDataItem()
            begin
                Changes('b-post');
            end;
        }
        dataitem(C; "QCL VI Row")
        {
            trigger OnPreDataItem()
            begin
                State.Seen('C', C);
                Changes('c-pre');
            end;
        }
        dataitem(D; "QCL VI Row")
        {
            DataItemTableView = sorting(Id) where(Id = filter(> 0));

            trigger OnPreDataItem()
            begin
                State.Seen('D', D);
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(State.Closes());
        end;
    }

    trigger OnPreReport()
    begin
        Changes('pre');
    end;

    trigger OnPostReport()
    begin
        State.Log('post');
        State.Seen('A', A);
        State.Seen('B', B);
        State.Seen('BN', BN);
        State.Seen('BNN', BNN);
        State.Seen('BT', BT);
        State.Seen('C', C);
        State.Seen('D', D);
    end;

    procedure ChangeAll()
    begin
        State.Change(A);
        State.Change(B);
        State.Change(BN);
        State.Change(BNN);
        State.Change(BT);
        State.Change(C);
        State.Change(D);
    end;

    var
        State: Codeunit "QCL VI State";
        Choice: Text;

    local procedure Changes(Place: Text)
    begin
        if not State.IsAt(Place) then
            exit;
        State.Log(Place);
        ChangeAll();
    end;
}

reportextension 99754 "QCL VI Items Ext" extends "QCL VI Items"
{
    dataset
    {
        modify(A)
        {
            trigger OnAfterPreDataItem()
            begin
                Changes('ext-a-pre');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Changes('ext-a-row');
            end;
        }
        addlast(B)
        {
            dataitem(XB; "QCL VI Row")
            {
                DataItemLink = Id = field(Id);

                trigger OnPreDataItem()
                begin
                    State.Seen('XB', XB);
                    Changes('xb-pre');
                end;
            }
        }
        addlast(C)
        {
            dataitem(X; "QCL VI Row")
            {
                dataitem(XN; "QCL VI Row")
                {
                    DataItemLink = Id = field(Id);

                    trigger OnPreDataItem()
                    begin
                        State.Seen('XN', XN);
                    end;
                }

                trigger OnPreDataItem()
                begin
                    State.Seen('X', X);
                    Changes('x-pre');
                end;
            }
        }
    }

    trigger OnPreReport()
    begin
        Changes('ext-pre');
    end;

    trigger OnPostReport()
    begin
        State.Seen('XB', XB);
        State.Seen('X', X);
        State.Seen('XN', XN);
    end;

    var
        State: Codeunit "QCL VI State";

    local procedure Changes(Place: Text)
    begin
        if not State.IsAt(Place) then
            exit;
        State.Log(Place);
        State.Change(B);
        State.Change(BN);
        State.Change(BNN);
        State.Change(BT);
        State.Change(C);
        State.Change(D);
        State.Change(XB);
        State.Change(X);
        State.Change(XN);
    end;
}

report 99762 "QCL VI Forms"
{
    dataset
    {
        dataitem(A; "QCL VI Row")
        {
            column(AId; Id) { }

            trigger OnPreDataItem()
            begin
                Changes('a-pre');
            end;
        }
        dataitem(C; "QCL VI Row")
        {
            column(CId; Id) { }

            trigger OnPreDataItem()
            begin
                State.Log(Shows('C', C));
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log('c' + Format(C.Id));
            end;
        }
        dataitem(D; "QCL VI Row")
        {
            DataItemTableView = sorting(Id) where(Id = filter(> 1));
            column(DId; Id) { }

            trigger OnPreDataItem()
            begin
                State.Log(Shows('D', D));
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log('d' + Format(D.Id));
            end;
        }
        dataitem(T; "QCL VI Row")
        {
            UseTemporary = true;
            column(TId; Id) { }

            trigger OnPreDataItem()
            begin
                State.Log(Shows('T', T));
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log('t' + Format(T.Id));
            end;
        }
        dataitem(N; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(NNumber; Number) { }

            trigger OnPreDataItem()
            begin
                State.Log('N ' + N.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log('n' + Format(N.Number));
            end;
        }
        dataitem(P; "QCL VI Row")
        {
            column(PId; Id) { }

            dataitem(Q; "QCL VI Row")
            {
                DataItemLink = Id = field(Id);
                column(QId; Id) { }

                trigger OnPreDataItem()
                begin
                    State.Log(Shows('Q', Q));
                    Changes('q-pre');
                end;

                trigger OnAfterGetRecord()
                begin
                    State.Log('q' + Format(Q.Id));
                end;
            }
            dataitem(R; Integer)
            {
                trigger OnPreDataItem()
                begin
                    State.Log('R ' + R.GetFilters());
                    if R.GetFilters() = '' then
                        R.SetRange(Number, 7);
                end;

                trigger OnAfterGetRecord()
                begin
                    State.Log('r' + Format(R.Number));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                State.Log('p' + Format(P.Id));
                Changes('p-row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(State.Closes());
        end;
    }

    procedure Form(NewForm: Text)
    begin
        FormText := NewForm;
    end;

    procedure ChangeNow(NewForm: Text)
    begin
        FormText := NewForm;
        Apply();
        FormText := '';
    end;

    var
        State: Codeunit "QCL VI State";
        Choice: Text;
        FormText: Text;

    local procedure Shows(Name: Text; var Row: Record "QCL VI Row"): Text
    var
        Group: Integer;
        Hidden: Text;
    begin
        Group := Row.FilterGroup();
        Row.FilterGroup(4);
        Hidden := Row.GetFilters();
        Row.FilterGroup(Group);
        exit(Name + ' ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' g' + Format(Group) + ' ' +
            Row.GetFilters() + ' h[' + Hidden + '] m' + Format(Row.MarkedOnly(), 0, 9) + ' v' + Format(Row.Id) + Row.Name);
    end;

    local procedure Changes(Place: Text)
    begin
        if State.IsAt(Place) then
            Apply();
    end;

    local procedure Apply()
    begin
        State.Log('!');
        case FormText of
            'range':
                begin
                    C.SetRange(Id, 2);
                    D.SetRange(Id, 3);
                    T.SetRange(Id, 2);
                    Q.SetRange(Name, 'B');
                end;
            'integer':
                begin
                    N.SetRange(Number, 1, 3);
                    R.SetRange(Number, 1, 2);
                end;
            'reset':
                begin
                    C.Reset();
                    D.Reset();
                    T.Reset();
                    N.Reset();
                    N.SetRange(Number, 4, 5);
                    Q.Reset();
                end;
            'clear':
                begin
                    Clear(C);
                    Clear(D);
                    Clear(Q);
                end;
            'mark':
                begin
                    C.Get(2);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    Q.Get(2);
                    Q.Mark(true);
                    Q.MarkedOnly(true);
                end;
            'group':
                begin
                    C.FilterGroup(4);
                    C.SetRange(Id, 2);
                    Q.FilterGroup(4);
                    Q.SetRange(Name, 'B');
                end;
            'descending':
                begin
                    C.Ascending(false);
                    D.Ascending(false);
                end;
            'view':
                begin
                    C.SetView('sorting(Name) order(descending) where(Id=const(3))');
                    D.SetView('sorting(Name) order(descending) where(Id=const(3))');
                end;
            'key':
                begin
                    C.SetCurrentKey(Name);
                    D.SetCurrentKey(Name);
                end;
            'values':
                begin
                    C.Id := 2;
                    C.Name := 'V';
                    Q.Id := 2;
                    Q.Name := 'V';
                end;
            'rows':
                begin
                    T.Id := 1;
                    T.Insert();
                    T.Id := 2;
                    T.Insert();
                    T.SetRange(Id, 2);
                end;
        end;
    end;
}
