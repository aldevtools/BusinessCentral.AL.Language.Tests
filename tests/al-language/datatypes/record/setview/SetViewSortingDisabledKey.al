// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setview-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 73675 "LT DKU Sort Row"; test codeunit 73675
// local object: the keys of the table are what the tests measure.
// Probe: SetView with SORTING on the field of a key with Enabled = false. SORTING on an enabled key of the same table is the control.
//   Finding: the disabled key behaves like the enabled one, on stored and on temporary rows and in both directions. SetView accepts
//   it and raises nothing, the rows come in its order, and GetView, CurrentKey and Ascending name it.
//   Measured by this pull request's CI run 49148109158 on 27.5, 28.5 and 29.0; the readings are asserted verbatim and the three
//   versions agree on all of them.
//   Nearest test: SetViewSortingNonKey.al (codeunit 70873) has SORTING on fields no key starts with. No test has a disabled key.
//   Table 73675: PK (Id), OffKey (OffValue), Enabled = false, OnKey (OnValue). Its four rows order differently by every key and
//   direction, so the order shows which key BC used:
//     Id 1,2,3,4    OffValue 2,4,1,3 (descending 3,1,4,2)    OnValue 3,1,2,4 (descending 4,2,1,3)
//   Tests, and the prefix of their reading keys:
//     SetView_DisabledKey_Stored (off), SetView_DisabledKey_Temporary (offtemp), and the controls SetView_EnabledKey_Stored (on),
//     SetView_EnabledKey_Temporary (ontemp)
//   Each sets SORTING(<field>) (<prefix>_up) and SORTING(<field>) ORDER(Descending) (<prefix>_down), each after Reset().
//   Readings: _setview ('ok', or |text and |code of the error), then _getview, _currentkey, _ascending and _order (the Ids FindSet and
//   Next give). Each is read in a TryFunction of its own; one that raises gives |text and |code (ObserveError) instead.
//   Not measured: SetCurrentKey and RecordRef.CurrentKeyIndex on a disabled key (a KeyRef.Active probe asks them);
//   RecordRef.SetView; a disabled key with two fields or with Unique = true; a SORTING list longer or shorter than the
//   disabled key; SourceTableView and DataItemTableView.
// BC versions: 27, 28, 29 by CI
table 73675 "LT DKU Sort Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; OffValue; Integer) { }
        field(3; OnValue; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(OffKey; OffValue) { Enabled = false; }
        key(OnKey; OnValue) { }
    }
}

codeunit 73675 "LT DKU Sorting Disabled Key"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the table starts empty, then gets its four rows.
    local procedure Initialize(var Row: Record "LT DKU Sort Row")
    begin
        Row.DeleteAll();
        AddRow(Row, 1, 30, 20);
        AddRow(Row, 2, 10, 30);
        AddRow(Row, 3, 40, 10);
        AddRow(Row, 4, 20, 40);
        // By OffValue: 2, 4, 1, 3. By OnValue: 3, 1, 2, 4.
    end;

    local procedure AddRow(var Row: Record "LT DKU Sort Row"; NewId: Integer; NewOffValue: Integer; NewOnValue: Integer)
    begin
        Row.Init();
        Row.Id := NewId;
        Row.OffValue := NewOffValue;
        Row.OnValue := NewOnValue;
        Row.Insert();
    end;

    [TryFunction]
    local procedure TrySetView(var Row: Record "LT DKU Sort Row"; View: Text)
    begin
        Row.SetView(View);
    end;

    [TryFunction]
    local procedure TryGetView(var Row: Record "LT DKU Sort Row"; var Result: Text)
    begin
        Result := Row.GetView();
    end;

    [TryFunction]
    local procedure TryCurrentKey(var Row: Record "LT DKU Sort Row"; var Result: Text)
    begin
        Result := Row.CurrentKey();
    end;

    [TryFunction]
    local procedure TryAscending(var Row: Record "LT DKU Sort Row"; var Result: Text)
    begin
        Result := Format(Row.Ascending());
    end;

    [TryFunction]
    local procedure TryOrder(var Row: Record "LT DKU Sort Row"; var Result: Text)
    begin
        Result := '';
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ',';
            until Row.Next() = 0;
    end;

    local procedure ObserveResult(var Observer: Codeunit "Probe Observer"; Reading: Text; Ok: Boolean; Result: Text)
    begin
        if Ok then
            Observer.Observe(Reading, Result)
        else
            Observer.ObserveError(Reading);
    end;

    local procedure ObserveView(var Observer: Codeunit "Probe Observer"; var Row: Record "LT DKU Sort Row"; Prefix: Text; View: Text)
    var
        Ok: Boolean;
        Result: Text;
    begin
        ClearLastError();
        Row.Reset();
        Ok := TrySetView(Row, View);
        ObserveResult(Observer, Prefix + '_setview', Ok, 'ok');
        Ok := TryGetView(Row, Result);
        ObserveResult(Observer, Prefix + '_getview', Ok, Result);
        Ok := TryCurrentKey(Row, Result);
        ObserveResult(Observer, Prefix + '_currentkey', Ok, Result);
        Ok := TryAscending(Row, Result);
        ObserveResult(Observer, Prefix + '_ascending', Ok, Result);
        Ok := TryOrder(Row, Result);
        ObserveResult(Observer, Prefix + '_order', Ok, Result);
    end;

    // SORTING on the disabled key, stored rows.
    [Test]
    procedure SetView_DisabledKey_Stored()
    var
        Row: Record "LT DKU Sort Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        ObserveView(Observer, Row, 'off_up', 'SORTING(OffValue)');
        ObserveView(Observer, Row, 'off_down', 'SORTING(OffValue) ORDER(Descending)');
        Observer.Expect('off_up_setview', 'ok');
        Observer.Expect('off_up_getview', 'VERSION(1) SORTING(OffValue)');
        Observer.Expect('off_up_currentkey', 'OffValue');
        Observer.Expect('off_up_ascending', 'Yes');
        Observer.Expect('off_up_order', '2,4,1,3,');
        Observer.Expect('off_down_setview', 'ok');
        Observer.Expect('off_down_getview', 'VERSION(1) SORTING(OffValue) ORDER(Descending)');
        Observer.Expect('off_down_currentkey', 'OffValue');
        Observer.Expect('off_down_ascending', 'No');
        Observer.Expect('off_down_order', '3,1,4,2,');
        Observer.Verify();
    end;

    // SORTING on the disabled key, temporary rows.
    [Test]
    procedure SetView_DisabledKey_Temporary()
    var
        TempRow: Record "LT DKU Sort Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(TempRow);
        ObserveView(Observer, TempRow, 'offtemp_up', 'SORTING(OffValue)');
        ObserveView(Observer, TempRow, 'offtemp_down', 'SORTING(OffValue) ORDER(Descending)');
        Observer.Expect('offtemp_up_setview', 'ok');
        Observer.Expect('offtemp_up_getview', 'VERSION(1) SORTING(OffValue)');
        Observer.Expect('offtemp_up_currentkey', 'OffValue');
        Observer.Expect('offtemp_up_ascending', 'Yes');
        Observer.Expect('offtemp_up_order', '2,4,1,3,');
        Observer.Expect('offtemp_down_setview', 'ok');
        Observer.Expect('offtemp_down_getview', 'VERSION(1) SORTING(OffValue) ORDER(Descending)');
        Observer.Expect('offtemp_down_currentkey', 'OffValue');
        Observer.Expect('offtemp_down_ascending', 'No');
        Observer.Expect('offtemp_down_order', '3,1,4,2,');
        Observer.Verify();
    end;

    // Control: SORTING on the enabled key, stored rows.
    [Test]
    procedure SetView_EnabledKey_Stored()
    var
        Row: Record "LT DKU Sort Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Row);
        ObserveView(Observer, Row, 'on_up', 'SORTING(OnValue)');
        ObserveView(Observer, Row, 'on_down', 'SORTING(OnValue) ORDER(Descending)');
        Observer.Expect('on_up_setview', 'ok');
        Observer.Expect('on_up_getview', 'VERSION(1) SORTING(OnValue)');
        Observer.Expect('on_up_currentkey', 'OnValue');
        Observer.Expect('on_up_ascending', 'Yes');
        Observer.Expect('on_up_order', '3,1,2,4,');
        Observer.Expect('on_down_setview', 'ok');
        Observer.Expect('on_down_getview', 'VERSION(1) SORTING(OnValue) ORDER(Descending)');
        Observer.Expect('on_down_currentkey', 'OnValue');
        Observer.Expect('on_down_ascending', 'No');
        Observer.Expect('on_down_order', '4,2,1,3,');
        Observer.Verify();
    end;

    // Control: SORTING on the enabled key, temporary rows.
    [Test]
    procedure SetView_EnabledKey_Temporary()
    var
        TempRow: Record "LT DKU Sort Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(TempRow);
        ObserveView(Observer, TempRow, 'ontemp_up', 'SORTING(OnValue)');
        ObserveView(Observer, TempRow, 'ontemp_down', 'SORTING(OnValue) ORDER(Descending)');
        Observer.Expect('ontemp_up_setview', 'ok');
        Observer.Expect('ontemp_up_getview', 'VERSION(1) SORTING(OnValue)');
        Observer.Expect('ontemp_up_currentkey', 'OnValue');
        Observer.Expect('ontemp_up_ascending', 'Yes');
        Observer.Expect('ontemp_up_order', '3,1,2,4,');
        Observer.Expect('ontemp_down_setview', 'ok');
        Observer.Expect('ontemp_down_getview', 'VERSION(1) SORTING(OnValue) ORDER(Descending)');
        Observer.Expect('ontemp_down_currentkey', 'OnValue');
        Observer.Expect('ontemp_down_ascending', 'No');
        Observer.Expect('ontemp_down_order', '4,2,1,3,');
        Observer.Verify();
    end;
}
