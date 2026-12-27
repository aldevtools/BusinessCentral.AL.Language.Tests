// Objects of RpcRequestPageCloseError.al: reports whose request page close triggers raise, alone and with a report extension.
// P0 has no extension. P1's extension declares no close trigger. P2's declares OnClosePage, P3's OnQueryClosePage, P4's both.
// Scope: in-scope
// singleinstance-shared-on-purpose: the log is one session-wide record the reports and extensions write to; every test
//   resets it before it runs.

codeunit 62055 "RPC Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Raiser: Text;
        Ending: Text;

    procedure Reset(NewRaiser: Text; NewEnding: Text)
    begin
        Entries := '';
        Raiser := NewRaiser;
        Ending := NewEnding;
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    begin
        exit(Entries);
    end;

    procedure Raises(Tag: Text): Boolean
    begin
        exit(Raiser = Tag);
    end;

    procedure Mode(): Text
    begin
        exit(Ending);
    end;
}

report 62055 "RPC P0"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            L.Add('bq');
            if L.Raises('BQ') then
                Error('bq boom');
            exit(true);
        end;

        trigger OnClosePage()
        begin
            L.Add('bc');
            if L.Raises('BC') then
                Error('bc boom');
        end;
    }

    trigger OnPreReport()
    begin
        L.Add('pre');
    end;

    var
        L: Codeunit "RPC Log";
        Opt: Boolean;
}

report 62056 "RPC P1"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            L.Add('bq');
            if L.Raises('BQ') then
                Error('bq boom');
            exit(true);
        end;

        trigger OnClosePage()
        begin
            L.Add('bc');
            if L.Raises('BC') then
                Error('bc boom');
        end;
    }

    trigger OnPreReport()
    begin
        L.Add('pre');
    end;

    var
        L: Codeunit "RPC Log";
        Opt: Boolean;
}

report 62057 "RPC P2"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            L.Add('bq');
            if L.Raises('BQ') then
                Error('bq boom');
            exit(true);
        end;

        trigger OnClosePage()
        begin
            L.Add('bc');
            if L.Raises('BC') then
                Error('bc boom');
        end;
    }

    trigger OnPreReport()
    begin
        L.Add('pre');
    end;

    var
        L: Codeunit "RPC Log";
        Opt: Boolean;
}

report 62058 "RPC P3"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            L.Add('bq');
            if L.Raises('BQ') then
                Error('bq boom');
            exit(true);
        end;

        trigger OnClosePage()
        begin
            L.Add('bc');
            if L.Raises('BC') then
                Error('bc boom');
        end;
    }

    trigger OnPreReport()
    begin
        L.Add('pre');
    end;

    var
        L: Codeunit "RPC Log";
        Opt: Boolean;
}

report 62059 "RPC P4"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Opt) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            L.Add('bq');
            if L.Raises('BQ') then
                Error('bq boom');
            exit(true);
        end;

        trigger OnClosePage()
        begin
            L.Add('bc');
            if L.Raises('BC') then
                Error('bc boom');
        end;
    }

    trigger OnPreReport()
    begin
        L.Add('pre');
    end;

    var
        L: Codeunit "RPC Log";
        Opt: Boolean;
}

reportextension 62055 "RPC E1" extends "RPC P1"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                EL.Add('erow');
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add('eopen');
        end;
    }

    var
        EL: Codeunit "RPC Log";
}

reportextension 62056 "RPC E2" extends "RPC P2"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                EL.Add('erow');
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add('eopen');
        end;

        trigger OnClosePage()
        begin
            EL.Add('ec');
            if EL.Raises('EC') then
                Error('ec boom');
        end;
    }

    var
        EL: Codeunit "RPC Log";
}

reportextension 62057 "RPC E3" extends "RPC P3"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                EL.Add('erow');
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add('eopen');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            EL.Add('eq');
            if EL.Raises('EQ') then
                Error('eq boom');
            exit(true);
        end;
    }

    var
        EL: Codeunit "RPC Log";
}

reportextension 62058 "RPC E4" extends "RPC P4"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                EL.Add('erow');
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add('eopen');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            EL.Add('eq');
            if EL.Raises('EQ') then
                Error('eq boom');
            exit(true);
        end;

        trigger OnClosePage()
        begin
            EL.Add('ec');
            if EL.Raises('EC') then
                Error('ec boom');
        end;
    }

    var
        EL: Codeunit "RPC Log";
}
