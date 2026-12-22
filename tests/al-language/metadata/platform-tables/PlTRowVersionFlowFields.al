// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-lastusedrowversion-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 72940 to 72942, codeunit 72947
// Probe: Database.LastUsedRowVersion after CalcFields of a FlowField (Sum, Count, Exist) over ANOTHER table while inserts of the current transaction are pending
// (runner issue 10819). Pending rows sit in the FlowField's source table, in an unrelated table, or in the table of the FlowField itself (0, 1 and 3 rows);
// the test then reads the pending row with Get and calls CalcFields once more after Commit. It asks only whether LastUsedRowVersion grew, never for a number.
// Three tables at once (rows pending in all of them) are read in two orders to show which table CalcFields handed row versions to.
// BC versions: 27+

table 72940 "LT RVF Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 72941 "LT RVF Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 72942 "LT RVF Flow"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; SumF; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT RVF Src".Amount);
        }
        field(3; CntF; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT RVF Src");
        }
        field(4; ExF; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("LT RVF Src" where(Id = field(Id)));
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}


codeunit 72947 "LT RVF Flow Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    local procedure Reset()
    var
        Src: Record "LT RVF Src";
        Other: Record "LT RVF Other";
        Flow: Record "LT RVF Flow";
    begin
        Src.DeleteAll();
        Other.DeleteAll();
        Flow.DeleteAll();
        Commit();
    end;

    local procedure Calc(var Flow: Record "LT RVF Flow"; Kind: Integer): Text
    begin
        case Kind of
            1:
                begin
                    Flow.CalcFields(SumF);
                    exit(Format(Flow.SumF));
                end;
            2:
                begin
                    Flow.CalcFields(CntF);
                    exit(Format(Flow.CntF));
                end;
            3:
                begin
                    Flow.CalcFields(ExF);
                    exit(Format(Flow.ExF));
                end;
        end;
    end;

    // Where: 1 pending inserts into the FlowField source table, 2 into an unrelated table, 3 into the table of the FlowField itself
    local procedure PendingOne(var Observer: Codeunit "Probe Observer"; Kind: Integer; Where: Integer; N: Integer)
    var
        Src: Record "LT RVF Src";
        Other: Record "LT RVF Other";
        Flow: Record "LT RVF Flow";
        Flow2: Record "LT RVF Flow";
        P: Text;
        i: Integer;
        Base: BigInteger;
        Cur: BigInteger;
    begin
        Reset();
        Src.Id := 1;
        Src.Amount := 5;
        Src.Insert();
        Flow.Id := 1;
        Flow.Insert();
        Commit();
        Flow.Get(1);
        P := 'n' + Format(N) + '_';
        Base := LastUsedRowVersion();
        for i := 1 to N do
            case Where of
                1:
                    begin
                        Src.Id := 10 + i;
                        Src.Amount := 1;
                        Src.Insert();
                    end;
                2:
                    begin
                        Other.Id := i;
                        Other.Insert();
                    end;
                3:
                    begin
                        Flow2.Id := 1 + i;
                        Flow2.Insert();
                    end;
            end;
        Cur := LastUsedRowVersion();
        BaseObserve(Observer, P + 'after_inserts_grew', Cur > Base);
        Base := Cur;
        Observer.Observe(P + 'value', Calc(Flow, Kind));
        Cur := LastUsedRowVersion();
        BaseObserve(Observer, P + 'calc_grew', Cur > Base);
        Base := Cur;
        if N > 0 then begin
            case Where of
                1:
                    Src.Get(10 + N);
                2:
                    Other.Get(N);
                3:
                    Flow2.Get(1 + N);
            end;
            Cur := LastUsedRowVersion();
            BaseObserve(Observer, P + 'get_pending_grew', Cur > Base);
            Base := Cur;
        end;
        Commit();
        Cur := LastUsedRowVersion();
        BaseObserve(Observer, P + 'commit_grew', Cur > Base);
        Base := Cur;
        Observer.Observe(P + 'value_after_commit', Calc(Flow, Kind));
        Cur := LastUsedRowVersion();
        BaseObserve(Observer, P + 'calc_after_commit_grew', Cur > Base);
    end;

    local procedure BaseObserve(var Observer: Codeunit "Probe Observer"; Name: Text; Value: Boolean)
    begin
        Observer.Observe(Name, Format(Value));
    end;

    local procedure PendingAll(var Observer: Codeunit "Probe Observer"; Kind: Integer; Reverse: Boolean)
    var
        Src: Record "LT RVF Src";
        Other: Record "LT RVF Other";
        Flow: Record "LT RVF Flow";
        Flow2: Record "LT RVF Flow";
        Base: BigInteger;
        Cur: BigInteger;
        Step: Integer;
        Which: Integer;
    begin
        Reset();
        Src.Id := 1;
        Src.Amount := 5;
        Src.Insert();
        Flow.Id := 1;
        Flow.Insert();
        Commit();
        Flow.Get(1);
        Base := LastUsedRowVersion();
        Src.Id := 11;
        Src.Insert();
        Src.Id := 12;
        Src.Insert();
        Other.Id := 1;
        Other.Insert();
        Other.Id := 2;
        Other.Insert();
        Flow2.Id := 2;
        Flow2.Insert();
        Flow2.Id := 3;
        Flow2.Insert();
        Cur := LastUsedRowVersion();
        BaseObserve(Observer, 'after_inserts_grew', Cur > Base);
        Base := Cur;
        Observer.Observe('value', Calc(Flow, Kind));
        Cur := LastUsedRowVersion();
        BaseObserve(Observer, 'calc_grew', Cur > Base);
        Base := Cur;
        for Step := 1 to 3 do begin
            if Reverse then
                Which := 4 - Step
            else
                Which := Step;
            case Which of
                1:
                    begin
                        Other.Get(2);
                        Cur := LastUsedRowVersion();
                        BaseObserve(Observer, 'step' + Format(Step) + '_get_other_grew', Cur > Base);
                    end;
                2:
                    begin
                        Src.Get(12);
                        Cur := LastUsedRowVersion();
                        BaseObserve(Observer, 'step' + Format(Step) + '_get_src_grew', Cur > Base);
                    end;
                3:
                    begin
                        Flow2.Get(3);
                        Cur := LastUsedRowVersion();
                        BaseObserve(Observer, 'step' + Format(Step) + '_get_flow_grew', Cur > Base);
                    end;
            end;
            Base := Cur;
        end;
    end;

    local procedure Cf_Sum_PendingSrc_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingOne(Observer, 1, 1, 0);
        PendingOne(Observer, 1, 1, 1);
        PendingOne(Observer, 1, 1, 3);
        Observer.Expect('n0_after_inserts_grew', 'No');
        Observer.Expect('n0_value', '5');
        Observer.Expect('n0_calc_grew', 'No');
        Observer.Expect('n0_commit_grew', 'No');
        Observer.Expect('n0_value_after_commit', '5');
        Observer.Expect('n0_calc_after_commit_grew', 'No');
        Observer.Expect('n1_after_inserts_grew', 'No');
        Observer.Expect('n1_value', '6');
        Observer.Expect('n1_calc_grew', 'Yes');
        Observer.Expect('n1_get_pending_grew', 'No');
        Observer.Expect('n1_commit_grew', 'No');
        Observer.Expect('n1_value_after_commit', '6');
        Observer.Expect('n1_calc_after_commit_grew', 'No');
        Observer.Expect('n3_after_inserts_grew', 'No');
        Observer.Expect('n3_value', '8');
        Observer.Expect('n3_calc_grew', 'Yes');
        Observer.Expect('n3_get_pending_grew', 'No');
        Observer.Expect('n3_commit_grew', 'No');
        Observer.Expect('n3_value_after_commit', '8');
        Observer.Expect('n3_calc_after_commit_grew', 'No');
    end;

    [Test]
    procedure Cf_Sum_PendingSrc()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Sum_PendingSrc_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Sum_PendingSrc_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Sum_PendingOther_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingOne(Observer, 1, 2, 1);
        PendingOne(Observer, 1, 2, 3);
        Observer.Expect('n1_after_inserts_grew', 'No');
        Observer.Expect('n1_value', '5');
        Observer.Expect('n1_calc_grew', 'No');
        Observer.Expect('n1_get_pending_grew', 'Yes');
        Observer.Expect('n1_commit_grew', 'No');
        Observer.Expect('n1_value_after_commit', '5');
        Observer.Expect('n1_calc_after_commit_grew', 'No');
        Observer.Expect('n3_after_inserts_grew', 'No');
        Observer.Expect('n3_value', '5');
        Observer.Expect('n3_calc_grew', 'No');
        Observer.Expect('n3_get_pending_grew', 'Yes');
        Observer.Expect('n3_commit_grew', 'No');
        Observer.Expect('n3_value_after_commit', '5');
        Observer.Expect('n3_calc_after_commit_grew', 'No');
    end;

    [Test]
    procedure Cf_Sum_PendingOther()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Sum_PendingOther_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Sum_PendingOther_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Sum_PendingFlow_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingOne(Observer, 1, 3, 1);
        PendingOne(Observer, 1, 3, 3);
        Observer.Expect('n1_after_inserts_grew', 'No');
        Observer.Expect('n1_value', '5');
        Observer.Expect('n1_calc_grew', 'No');
        Observer.Expect('n1_get_pending_grew', 'Yes');
        Observer.Expect('n1_commit_grew', 'No');
        Observer.Expect('n1_value_after_commit', '5');
        Observer.Expect('n1_calc_after_commit_grew', 'No');
        Observer.Expect('n3_after_inserts_grew', 'No');
        Observer.Expect('n3_value', '5');
        Observer.Expect('n3_calc_grew', 'No');
        Observer.Expect('n3_get_pending_grew', 'Yes');
        Observer.Expect('n3_commit_grew', 'No');
        Observer.Expect('n3_value_after_commit', '5');
        Observer.Expect('n3_calc_after_commit_grew', 'No');
    end;

    [Test]
    procedure Cf_Sum_PendingFlow()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Sum_PendingFlow_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Sum_PendingFlow_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Count_PendingSrc_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingOne(Observer, 2, 1, 0);
        PendingOne(Observer, 2, 1, 1);
        PendingOne(Observer, 2, 1, 3);
        Observer.Expect('n0_after_inserts_grew', 'No');
        Observer.Expect('n0_value', '1');
        Observer.Expect('n0_calc_grew', 'No');
        Observer.Expect('n0_commit_grew', 'No');
        Observer.Expect('n0_value_after_commit', '1');
        Observer.Expect('n0_calc_after_commit_grew', 'No');
        Observer.Expect('n1_after_inserts_grew', 'No');
        Observer.Expect('n1_value', '2');
        Observer.Expect('n1_calc_grew', 'Yes');
        Observer.Expect('n1_get_pending_grew', 'No');
        Observer.Expect('n1_commit_grew', 'No');
        Observer.Expect('n1_value_after_commit', '2');
        Observer.Expect('n1_calc_after_commit_grew', 'No');
        Observer.Expect('n3_after_inserts_grew', 'No');
        Observer.Expect('n3_value', '4');
        Observer.Expect('n3_calc_grew', 'Yes');
        Observer.Expect('n3_get_pending_grew', 'No');
        Observer.Expect('n3_commit_grew', 'No');
        Observer.Expect('n3_value_after_commit', '4');
        Observer.Expect('n3_calc_after_commit_grew', 'No');
    end;

    [Test]
    procedure Cf_Count_PendingSrc()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Count_PendingSrc_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Count_PendingSrc_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Count_PendingOther_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingOne(Observer, 2, 2, 1);
        PendingOne(Observer, 2, 2, 3);
        Observer.Expect('n1_after_inserts_grew', 'No');
        Observer.Expect('n1_value', '1');
        Observer.Expect('n1_calc_grew', 'No');
        Observer.Expect('n1_get_pending_grew', 'Yes');
        Observer.Expect('n1_commit_grew', 'No');
        Observer.Expect('n1_value_after_commit', '1');
        Observer.Expect('n1_calc_after_commit_grew', 'No');
        Observer.Expect('n3_after_inserts_grew', 'No');
        Observer.Expect('n3_value', '1');
        Observer.Expect('n3_calc_grew', 'No');
        Observer.Expect('n3_get_pending_grew', 'Yes');
        Observer.Expect('n3_commit_grew', 'No');
        Observer.Expect('n3_value_after_commit', '1');
        Observer.Expect('n3_calc_after_commit_grew', 'No');
    end;

    [Test]
    procedure Cf_Count_PendingOther()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Count_PendingOther_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Count_PendingOther_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Count_PendingFlow_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingOne(Observer, 2, 3, 1);
        PendingOne(Observer, 2, 3, 3);
        Observer.Expect('n1_after_inserts_grew', 'No');
        Observer.Expect('n1_value', '1');
        Observer.Expect('n1_calc_grew', 'No');
        Observer.Expect('n1_get_pending_grew', 'Yes');
        Observer.Expect('n1_commit_grew', 'No');
        Observer.Expect('n1_value_after_commit', '1');
        Observer.Expect('n1_calc_after_commit_grew', 'No');
        Observer.Expect('n3_after_inserts_grew', 'No');
        Observer.Expect('n3_value', '1');
        Observer.Expect('n3_calc_grew', 'No');
        Observer.Expect('n3_get_pending_grew', 'Yes');
        Observer.Expect('n3_commit_grew', 'No');
        Observer.Expect('n3_value_after_commit', '1');
        Observer.Expect('n3_calc_after_commit_grew', 'No');
    end;

    [Test]
    procedure Cf_Count_PendingFlow()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Count_PendingFlow_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Count_PendingFlow_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Exist_PendingSrc_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingOne(Observer, 3, 1, 0);
        PendingOne(Observer, 3, 1, 1);
        PendingOne(Observer, 3, 1, 3);
        Observer.Expect('n0_after_inserts_grew', 'No');
        Observer.Expect('n0_value', 'Yes');
        Observer.Expect('n0_calc_grew', 'No');
        Observer.Expect('n0_commit_grew', 'No');
        Observer.Expect('n0_value_after_commit', 'Yes');
        Observer.Expect('n0_calc_after_commit_grew', 'No');
        Observer.Expect('n1_after_inserts_grew', 'No');
        Observer.Expect('n1_value', 'Yes');
        Observer.Expect('n1_calc_grew', 'Yes');
        Observer.Expect('n1_get_pending_grew', 'No');
        Observer.Expect('n1_commit_grew', 'No');
        Observer.Expect('n1_value_after_commit', 'Yes');
        Observer.Expect('n1_calc_after_commit_grew', 'No');
        Observer.Expect('n3_after_inserts_grew', 'No');
        Observer.Expect('n3_value', 'Yes');
        Observer.Expect('n3_calc_grew', 'Yes');
        Observer.Expect('n3_get_pending_grew', 'No');
        Observer.Expect('n3_commit_grew', 'No');
        Observer.Expect('n3_value_after_commit', 'Yes');
        Observer.Expect('n3_calc_after_commit_grew', 'No');
    end;

    [Test]
    procedure Cf_Exist_PendingSrc()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Exist_PendingSrc_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Exist_PendingSrc_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Exist_PendingOther_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingOne(Observer, 3, 2, 1);
        PendingOne(Observer, 3, 2, 3);
        Observer.Expect('n1_after_inserts_grew', 'No');
        Observer.Expect('n1_value', 'Yes');
        Observer.Expect('n1_calc_grew', 'No');
        Observer.Expect('n1_get_pending_grew', 'Yes');
        Observer.Expect('n1_commit_grew', 'No');
        Observer.Expect('n1_value_after_commit', 'Yes');
        Observer.Expect('n1_calc_after_commit_grew', 'No');
        Observer.Expect('n3_after_inserts_grew', 'No');
        Observer.Expect('n3_value', 'Yes');
        Observer.Expect('n3_calc_grew', 'No');
        Observer.Expect('n3_get_pending_grew', 'Yes');
        Observer.Expect('n3_commit_grew', 'No');
        Observer.Expect('n3_value_after_commit', 'Yes');
        Observer.Expect('n3_calc_after_commit_grew', 'No');
    end;

    [Test]
    procedure Cf_Exist_PendingOther()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Exist_PendingOther_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Exist_PendingOther_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Exist_PendingFlow_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingOne(Observer, 3, 3, 1);
        PendingOne(Observer, 3, 3, 3);
        Observer.Expect('n1_after_inserts_grew', 'No');
        Observer.Expect('n1_value', 'Yes');
        Observer.Expect('n1_calc_grew', 'No');
        Observer.Expect('n1_get_pending_grew', 'Yes');
        Observer.Expect('n1_commit_grew', 'No');
        Observer.Expect('n1_value_after_commit', 'Yes');
        Observer.Expect('n1_calc_after_commit_grew', 'No');
        Observer.Expect('n3_after_inserts_grew', 'No');
        Observer.Expect('n3_value', 'Yes');
        Observer.Expect('n3_calc_grew', 'No');
        Observer.Expect('n3_get_pending_grew', 'Yes');
        Observer.Expect('n3_commit_grew', 'No');
        Observer.Expect('n3_value_after_commit', 'Yes');
        Observer.Expect('n3_calc_after_commit_grew', 'No');
    end;

    [Test]
    procedure Cf_Exist_PendingFlow()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Exist_PendingFlow_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Exist_PendingFlow_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Sum_PendingAllThree_ReadsOtherFirst_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingAll(Observer, 1, false);
        Observer.Expect('after_inserts_grew', 'No');
        Observer.Expect('value', '15');
        Observer.Expect('calc_grew', 'Yes');
        Observer.Expect('step1_get_other_grew', 'Yes');
        Observer.Expect('step2_get_src_grew', 'No');
        Observer.Expect('step3_get_flow_grew', 'Yes');
    end;

    [Test]
    procedure Cf_Sum_PendingAllThree_ReadsOtherFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Sum_PendingAllThree_ReadsOtherFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Sum_PendingAllThree_ReadsOtherFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Sum_PendingAllThree_ReadsFlowFirst_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingAll(Observer, 1, true);
        Observer.Expect('after_inserts_grew', 'No');
        Observer.Expect('value', '15');
        Observer.Expect('calc_grew', 'Yes');
        Observer.Expect('step1_get_flow_grew', 'Yes');
        Observer.Expect('step2_get_src_grew', 'No');
        Observer.Expect('step3_get_other_grew', 'Yes');
    end;

    [Test]
    procedure Cf_Sum_PendingAllThree_ReadsFlowFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Sum_PendingAllThree_ReadsFlowFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Sum_PendingAllThree_ReadsFlowFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Count_PendingAllThree_ReadsOtherFirst_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingAll(Observer, 2, false);
        Observer.Expect('after_inserts_grew', 'No');
        Observer.Expect('value', '3');
        Observer.Expect('calc_grew', 'Yes');
        Observer.Expect('step1_get_other_grew', 'Yes');
        Observer.Expect('step2_get_src_grew', 'No');
        Observer.Expect('step3_get_flow_grew', 'Yes');
    end;

    [Test]
    procedure Cf_Count_PendingAllThree_ReadsOtherFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Count_PendingAllThree_ReadsOtherFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Count_PendingAllThree_ReadsOtherFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Count_PendingAllThree_ReadsFlowFirst_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingAll(Observer, 2, true);
        Observer.Expect('after_inserts_grew', 'No');
        Observer.Expect('value', '3');
        Observer.Expect('calc_grew', 'Yes');
        Observer.Expect('step1_get_flow_grew', 'Yes');
        Observer.Expect('step2_get_src_grew', 'No');
        Observer.Expect('step3_get_other_grew', 'Yes');
    end;

    [Test]
    procedure Cf_Count_PendingAllThree_ReadsFlowFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Count_PendingAllThree_ReadsFlowFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Count_PendingAllThree_ReadsFlowFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Exist_PendingAllThree_ReadsOtherFirst_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingAll(Observer, 3, false);
        Observer.Expect('after_inserts_grew', 'No');
        Observer.Expect('value', 'Yes');
        Observer.Expect('calc_grew', 'Yes');
        Observer.Expect('step1_get_other_grew', 'Yes');
        Observer.Expect('step2_get_src_grew', 'No');
        Observer.Expect('step3_get_flow_grew', 'Yes');
    end;

    [Test]
    procedure Cf_Exist_PendingAllThree_ReadsOtherFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Exist_PendingAllThree_ReadsOtherFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Exist_PendingAllThree_ReadsOtherFirst_Body(Observer);
        Observer.Verify();
    end;

    local procedure Cf_Exist_PendingAllThree_ReadsFlowFirst_Body(var Observer: Codeunit "Probe Observer")
    begin
        PendingAll(Observer, 3, true);
        Observer.Expect('after_inserts_grew', 'No');
        Observer.Expect('value', 'Yes');
        Observer.Expect('calc_grew', 'Yes');
        Observer.Expect('step1_get_flow_grew', 'Yes');
        Observer.Expect('step2_get_src_grew', 'No');
        Observer.Expect('step3_get_other_grew', 'Yes');
    end;

    [Test]
    procedure Cf_Exist_PendingAllThree_ReadsFlowFirst()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Cf_Exist_PendingAllThree_ReadsFlowFirst_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Cf_Exist_PendingAllThree_ReadsFlowFirst_Body(Observer);
        Observer.Verify();
    end;
}
