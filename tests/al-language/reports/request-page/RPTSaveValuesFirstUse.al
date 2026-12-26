// A SaveValues report without an extension: what a report variable holds from its first use on. The same for a report with an extension:
// codeunit 87981, Ext_StoreBetween*.
// Fixtures used: the objects of this file, Probe Observer (codeunit 69160).
report 87987 "RPT SVX Own"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                field(OwnText; OwnTextVal) { ApplicationArea = All; Caption = 'Own text'; }
                field(OwnInt; OwnIntVal) { ApplicationArea = All; Caption = 'Own int'; }
            }
        }

        trigger OnInit()
        begin
            Log.Add('page init text=' + OwnTextVal);
        end;

        trigger OnOpenPage()
        begin
            Log.Add('page open text=' + OwnTextVal);
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init text=' + OwnTextVal);
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre text=' + OwnTextVal + ' int=' + Format(OwnIntVal, 0, 9));
    end;

    var
        Log: Codeunit "RPT SVX Own Log";
        OwnTextVal: Text[30];
        OwnIntVal: Integer;

    procedure GetValues(): Text
    begin
        exit(OwnTextVal + '/' + Format(OwnIntVal, 0, 9));
    end;

    procedure SetOwnText(NewText: Text[30])
    begin
        OwnTextVal := NewText;
    end;
}

codeunit 87988 "RPT SVX First Use Tests"
{
    // local object: each test commits, and runs the reports of this topic.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVX Own Log";
        DoSet: Boolean;
        SetText: Text[30];
        SetInt: Integer;
        SetFlag: Boolean;
        ShapeName: Text;

    // First: no earlier test has stored a value of report 87987.
    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure Own_FirstUseBeforeAnyStore()
    var
        Rep: Report "RPT SVX Own";
    begin
        Obs.Observe('read', Rep.GetValues() + ' log=' + Log.Take());
        StoreOwn('first', 1);
        Obs.Observe('read after the store', Rep.GetValues() + ' log=' + Log.Take());
        ShowOwn(Rep, 'run');
        Obs.Expect('read', '/0 log=init text=;page init text=;');
        Obs.Expect('read after the store', '/0 log=');
        Obs.Expect('run shown', '/0');
        Obs.Expect('run log', 'page open text=;pre text= int=0;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure Own_GetterBeforeTheRun()
    var
        Rep: Report "RPT SVX Own";
        Page: Report "RPT SVX Own";
        Parameters: Text;
    begin
        StoreOwn('stored', 7);
        Obs.Observe('read', Rep.GetValues() + ' log=' + Log.Take());
        ShowOwn(Rep, 'run');
        Quiet('variable request page');
        Parameters := Page.RunRequestPage();
        Obs.Observe('variable request page log', Log.Take());
        Quiet('static request page');
        Parameters := Report.RunRequestPage(Report::"RPT SVX Own");
        Obs.Observe('static request page log', Log.Take());
        Obs.Expect('read', 'stored/7 log=init text=;page init text=;');
        Obs.Expect('run shown', 'stored/7');
        Obs.Expect('run log', 'page open text=stored;pre text=stored int=7;');
        Obs.Expect('variable request page shown', 'stored/7');
        Obs.Expect('variable request page log', 'init text=;page init text=;page open text=stored;');
        Obs.Expect('static request page shown', '/0');
        Obs.Expect('static request page log', 'init text=;page init text=;page open text=;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure Own_StoreBetweenGetterAndRun()
    var
        Rep: Report "RPT SVX Own";
    begin
        StoreOwn('stored', 7);
        Obs.Observe('read', Rep.GetValues());
        StoreOwn('other', 8);
        Obs.Observe('read again', Rep.GetValues());
        ShowOwn(Rep, 'run');
        Obs.Expect('read', 'stored/7');
        Obs.Expect('read again', 'stored/7');
        Obs.Expect('run shown', 'stored/7');
        Obs.Expect('run log', 'page open text=stored;pre text=stored int=7;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure Own_StoreBetweenWriteAndRun()
    var
        Rep: Report "RPT SVX Own";
    begin
        StoreOwn('stored', 7);
        Rep.SetOwnText('caller');
        StoreOwn('other', 8);
        ShowOwn(Rep, 'run');
        Obs.Expect('run shown', 'caller/7');
        Obs.Expect('run log', 'page open text=caller;pre text=caller int=7;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure Own_StoreBetweenBuiltinAndRun()
    var
        Rep: Report "RPT SVX Own";
    begin
        StoreOwn('stored', 7);
        Rep.UseRequestPage(true);
        Obs.Observe('builtin log', Log.Take());
        StoreOwn('other', 8);
        ShowOwn(Rep, 'run');
        Obs.Expect('builtin log', 'init text=;page init text=;');
        Obs.Expect('run shown', 'stored/7');
        Obs.Expect('run log', 'page open text=stored;pre text=stored int=7;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure Own_StoreBetweenGetterAndRunWithoutPage()
    var
        Rep: Report "RPT SVX Own";
    begin
        StoreOwn('stored', 7);
        Obs.Observe('read', Rep.GetValues());
        StoreOwn('other', 8);
        Rep.UseRequestPage(false);
        ShowOwn(Rep, 'run');
        Obs.Expect('read', 'stored/7');
        Obs.Expect('run log', 'pre text=stored int=7;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure Own_WriteThenRequestPage()
    var
        Rep: Report "RPT SVX Own";
        Parameters: Text;
    begin
        StoreOwn('stored', 7);
        Rep.SetOwnText('caller');
        Quiet('request page');
        Parameters := Rep.RunRequestPage();
        Obs.Observe('request page log', Log.Take());
        Obs.Expect('request page shown', 'caller/7');
        Obs.Expect('request page log', 'page open text=caller;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure Own_GetterAfterARun()
    var
        Rep: Report "RPT SVX Own";
    begin
        StoreOwn('stored', 7);
        Prepare(true, 'run', 9, 'run');
        Rep.Run();
        Log.Take();
        Obs.Observe('read', Rep.GetValues() + ' log=' + Log.Take());
        StoreOwn('other', 8);
        Obs.Observe('read again', Rep.GetValues());
        ShowOwn(Rep, 'second run');
        Obs.Expect('read', 'run/9 log=init text=;page init text=;');
        Obs.Expect('read again', 'run/9');
        Obs.Expect('second run shown', 'run/9');
        Obs.Expect('second run log', 'page open text=run;pre text=run int=9;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure Own_RunWithoutPageNeverUsed()
    var
        Rep: Report "RPT SVX Own";
    begin
        StoreOwn('stored', 7);
        Rep.UseRequestPage(false);
        ShowOwn(Rep, 'variable');
        Quiet('static');
        Report.RunModal(Report::"RPT SVX Own", false);
        Obs.Observe('static log', Log.Take());
        Obs.Expect('variable log', 'pre text=stored int=7;');
        Obs.Expect('static log', 'init text=;page init text=;pre text=stored int=7;');
        Obs.Verify();
    end;

    local procedure StoreOwn(NewText: Text[30]; NewInt: Integer)
    begin
        Prepare(true, NewText, NewInt, 'store');
        Report.RunModal(Report::"RPT SVX Own");
        Quiet('after the store');
    end;

    local procedure ShowOwn(var Rep: Report "RPT SVX Own"; NewShapeName: Text)
    begin
        Quiet(NewShapeName);
        Rep.RunModal();
        Obs.Observe(NewShapeName + ' log', Log.Take());
    end;

    local procedure Quiet(NewShapeName: Text)
    begin
        Prepare(false, '', 0, NewShapeName);
    end;

    local procedure Prepare(NewDoSet: Boolean; NewText: Text[30]; NewInt: Integer; NewShapeName: Text)
    begin
        Commit();
        Log.Take();
        DoSet := NewDoSet;
        SetText := NewText;
        SetInt := NewInt;
        ShapeName := NewShapeName;
    end;

    [RequestPageHandler]
    procedure OwnHandler(var RP: TestRequestPage "RPT SVX Own")
    begin
        if DoSet then begin
            RP.OwnText.SetValue(SetText);
            RP.OwnInt.SetValue(SetInt);
            RP.OK().Invoke();
        end else begin
            Obs.Observe(ShapeName + ' shown', RP.OwnText.Value() + '/' + RP.OwnInt.Value());
            RP.OK().Invoke();
        end;
    end;
}

codeunit 87994 "RPT SVX Own Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}
