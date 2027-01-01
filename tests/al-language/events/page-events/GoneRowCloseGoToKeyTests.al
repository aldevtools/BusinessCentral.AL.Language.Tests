// A Card closed by an action that deletes the row it shows, where the row was reached by TestPage.GoToKey, by
// SetRecord, or both. Each cell is one run of the page; its log lists what the action, the triggers, the close
// event subscribers (Eq = OnQueryClosePageEvent, Ec = OnClosePageEvent), the page variable (n), GetRecord (g)
// and the database (db, count/sum of ids) saw. A row is "Id:Num" followed by "c" and the record's Count.
// r, c and p are rows or part lines read after the delete.
//
// Pages: T temporary, D database with subscribers, N database without subscriber, B no trigger and no subscriber,
// L with a ListPart, C with a CardPart, R/C/X/S/Q/QL one kind of record trigger each, BS close subscribers only.
// "_r_" tests delete through a RunObject codeunit action, the others in OnAction. "reset" resets Rec's filters first.
codeunit 95736 "LT GPK Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        T: Codeunit "LT GPK Trace";
        Nav: Boolean;

    // Rows reached by TestPage.GoToKey on a page opened without SetRecord. Cells are rows.position.
    [Test] [HandlerFunctions('HT')] procedure T_a_none() begin Assert.AreEqual(Kept(), Run('T', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HT')] procedure T_a_reset() begin Assert.AreEqual(Kept(), Run('T', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HT')] procedure T_r_none() begin Assert.AreEqual(Kept(), Run('T', 'R', 'none'), ''); end;
    [Test] [HandlerFunctions('HT')] procedure T_r_reset() begin Assert.AreEqual(Kept(), Run('T', 'R', 'reset'), ''); end;
    [Test] [HandlerFunctions('HTL')] procedure TL_a_none() begin Assert.AreEqual(Kept(), Run('TL', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HTL')] procedure TL_a_reset() begin Assert.AreEqual(Kept(), Run('TL', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HTL')] procedure TL_r_none() begin Assert.AreEqual(Kept(), Run('TL', 'R', 'none'), ''); end;
    [Test] [HandlerFunctions('HTL')] procedure TL_r_reset() begin Assert.AreEqual(Kept(), Run('TL', 'R', 'reset'), ''); end;
    [Test] [HandlerFunctions('HTC')] procedure TC_a_none() begin Assert.AreEqual(Kept(), Run('TC', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HTC')] procedure TC_a_reset() begin Assert.AreEqual(Kept(), Run('TC', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HTC')] procedure TC_r_none() begin Assert.AreEqual(Kept(), Run('TC', 'R', 'none'), ''); end;
    [Test] [HandlerFunctions('HTC')] procedure TC_r_reset() begin Assert.AreEqual(Kept(), Run('TC', 'R', 'reset'), ''); end;

    [Test] [HandlerFunctions('HD')] procedure D_a_none() begin Assert.AreEqual(Moved(), Run('D', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HD')] procedure D_a_reset() begin Assert.AreEqual(MovedReset(), Run('D', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HD')] procedure D_r_none() begin Assert.AreEqual(Stayed(), Run('D', 'R', 'none'), ''); end;
    [Test] [HandlerFunctions('HD')] procedure D_r_reset() begin Assert.AreEqual(Stayed(), Run('D', 'R', 'reset'), ''); end;
    [Test] [HandlerFunctions('HDL')] procedure DL_a_none() begin Assert.AreEqual(Moved(), Run('DL', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HDL')] procedure DL_a_reset() begin Assert.AreEqual(MovedReset(), Run('DL', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HDL')] procedure DL_r_none() begin Assert.AreEqual(Stayed(), Run('DL', 'R', 'none'), ''); end;
    [Test] [HandlerFunctions('HDL')] procedure DL_r_reset() begin Assert.AreEqual(Stayed(), Run('DL', 'R', 'reset'), ''); end;
    [Test] [HandlerFunctions('HDC')] procedure DC_a_none() begin Assert.AreEqual(Moved(), Run('DC', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HDC')] procedure DC_a_reset() begin Assert.AreEqual(MovedReset(), Run('DC', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HDC')] procedure DC_r_none() begin Assert.AreEqual(Stayed(), Run('DC', 'R', 'none'), ''); end;
    [Test] [HandlerFunctions('HDC')] procedure DC_r_reset() begin Assert.AreEqual(Stayed(), Run('DC', 'R', 'reset'), ''); end;

    [Test] [HandlerFunctions('HN')] procedure N_a_none() begin Assert.AreEqual(NoSubs(Moved()), Run('N', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HN')] procedure N_a_reset() begin Assert.AreEqual(NoSubs(MovedReset()), Run('N', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HN')] procedure N_r_none() begin Assert.AreEqual(NoSubs(Stayed()), Run('N', 'R', 'none'), ''); end;
    [Test] [HandlerFunctions('HN')] procedure N_r_reset() begin Assert.AreEqual(NoSubs(Stayed()), Run('N', 'R', 'reset'), ''); end;
    [Test] [HandlerFunctions('HNL')] procedure NL_a_none() begin Assert.AreEqual(NoSubs(Moved()), Run('NL', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HNL')] procedure NL_a_reset() begin Assert.AreEqual(NoSubs(MovedReset()), Run('NL', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HNL')] procedure NL_r_none() begin Assert.AreEqual(NoSubs(Stayed()), Run('NL', 'R', 'none'), ''); end;
    [Test] [HandlerFunctions('HNL')] procedure NL_r_reset() begin Assert.AreEqual(NoSubs(Stayed()), Run('NL', 'R', 'reset'), ''); end;
    [Test] [HandlerFunctions('HNC')] procedure NC_a_none() begin Assert.AreEqual(NoSubs(Moved()), Run('NC', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HNC')] procedure NC_a_reset() begin Assert.AreEqual(NoSubs(MovedReset()), Run('NC', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HNC')] procedure NC_r_none() begin Assert.AreEqual(NoSubs(Stayed()), Run('NC', 'R', 'none'), ''); end;
    [Test] [HandlerFunctions('HNC')] procedure NC_r_reset() begin Assert.AreEqual(NoSubs(Stayed()), Run('NC', 'R', 'reset'), ''); end;

    [Test] [HandlerFunctions('HB')] procedure B_a_none() begin Assert.AreEqual(Bare(), Run('B', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HB')] procedure B_a_reset() begin Assert.AreEqual(BareReset(), Run('B', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HB')] procedure B_r_none() begin Assert.AreEqual(BareStayed(), Run('B', 'R', 'none'), ''); end;
    [Test] [HandlerFunctions('HB')] procedure B_r_reset() begin Assert.AreEqual(BareStayed(), Run('B', 'R', 'reset'), ''); end;
    [Test] [HandlerFunctions('HBL')] procedure BL_a_none() begin Assert.AreEqual(Bare(), Run('BL', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HBL')] procedure BL_a_reset() begin Assert.AreEqual(BareReset(), Run('BL', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HBL')] procedure BL_r_none() begin Assert.AreEqual(BareStayed(), Run('BL', 'R', 'none'), ''); end;
    [Test] [HandlerFunctions('HBL')] procedure BL_r_reset() begin Assert.AreEqual(BareStayed(), Run('BL', 'R', 'reset'), ''); end;
    [Test] [HandlerFunctions('HBC')] procedure BC_a_none() begin Assert.AreEqual(Bare(), Run('BC', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HBC')] procedure BC_a_reset() begin Assert.AreEqual(BareReset(), Run('BC', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HBC')] procedure BC_r_none() begin Assert.AreEqual(BareStayed(), Run('BC', 'R', 'none'), ''); end;
    [Test] [HandlerFunctions('HBC')] procedure BC_r_reset() begin Assert.AreEqual(BareStayed(), Run('BC', 'R', 'reset'), ''); end;

    // Rows 1 to 3 of 3: o = SetRecord to the row, g = SetRecord to row 1 and then GoToKey to the row.
    [Test] [HandlerFunctions('HR')] procedure R_none() begin Assert.AreEqual(OnRow('r2;', 'r3;', 'r2;', 'r1;'), RunOpened('R', 'none'), ''); end;
    [Test] [HandlerFunctions('HR')] procedure R_reset() begin Assert.AreEqual(OnRow('r2;', 'r3;', 'r2;', 'r1;'), RunOpened('R', 'reset'), ''); end;
    [Test] [HandlerFunctions('HC')] procedure C_none() begin Assert.AreEqual(OnRow('', '', '', ''), RunOpened('C', 'none'), ''); end;
    [Test] [HandlerFunctions('HC')] procedure C_reset() begin Assert.AreEqual(OnRow('', '', '', ''), RunOpened('C', 'reset'), ''); end;
    [Test] [HandlerFunctions('HX')] procedure X_none() begin Assert.AreEqual(OnRow('r2;', 'r3;', 'r2;', 'r1;'), RunOpened('X', 'none'), ''); end;
    [Test] [HandlerFunctions('HX')] procedure X_reset() begin Assert.AreEqual(OnRow('r2;', 'r3;', 'r2;', 'r1;'), RunOpened('X', 'reset'), ''); end;
    [Test] [HandlerFunctions('HS')] procedure S_none() begin Assert.AreEqual(OnRow('r2;', 'r3;', 'r2;', 'r1;'), RunOpened('S', 'none'), ''); end;
    [Test] [HandlerFunctions('HS')] procedure S_reset() begin Assert.AreEqual(OnRow('r2;', 'r3;', 'r2;', 'r1;'), RunOpened('S', 'reset'), ''); end;
    [Test] [HandlerFunctions('HQ')] procedure Q_none() begin Assert.AreEqual(OnRow('r2;', 'r3;', 'r2;', 'r1;'), RunOpened('Q', 'none'), ''); end;
    [Test] [HandlerFunctions('HQ')] procedure Q_reset() begin Assert.AreEqual(OnRow('r2;', 'r3;', 'r2;', 'r1;'), RunOpened('Q', 'reset'), ''); end;
    [Test] [HandlerFunctions('HQL')] procedure QL_none() begin Assert.AreEqual(OnRow('r2;', 'r3;', 'r2;', 'r1;'), RunOpened('QL', 'none'), ''); end;
    [Test] [HandlerFunctions('HQL')] procedure QL_reset() begin Assert.AreEqual(OnRow('r2;', 'r3;', 'r2;', 'r1;'), RunOpened('QL', 'reset'), ''); end;
    [Test] [HandlerFunctions('HN')] procedure N_none() begin Assert.AreEqual(OnRowNoSubs(), RunOpened('N', 'none'), ''); end;
    [Test] [HandlerFunctions('HN')] procedure N_reset() begin Assert.AreEqual(OnRowNoSubs(), RunOpened('N', 'reset'), ''); end;

    // SetRecord to row S, then GoToKey to row K of 5. Cells are S.K.
    [Test] [HandlerFunctions('HD')] procedure SR_D_none() begin Assert.AreEqual(SRDatabase(), RunSR('D', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HD')] procedure SR_D_reset() begin Assert.AreEqual(SRDatabase(), RunSR('D', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HD')] procedure SR_D_r_none() begin Assert.AreEqual(SRRunObject(), RunSR('D', 'R', 'none'), ''); end;
    [Test] [HandlerFunctions('HN')] procedure SR_N_none() begin Assert.AreEqual(NoSubs(SRDatabase()), RunSR('N', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HN')] procedure SR_N_reset() begin Assert.AreEqual(NoSubs(SRDatabase()), RunSR('N', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HBS')] procedure SR_BS_none() begin Assert.AreEqual(SRSubsOnly(), RunSR('BS', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HBS')] procedure SR_BS_reset() begin Assert.AreEqual(SRSubsOnly(), RunSR('BS', 'A', 'reset'), ''); end;
    [Test] [HandlerFunctions('HT')] procedure SR_T_none() begin Assert.AreEqual(SRTemporary(), RunSR('T', 'A', 'none'), ''); end;
    [Test] [HandlerFunctions('HT')] procedure SR_T_reset() begin Assert.AreEqual(SRTemporary(), RunSR('T', 'A', 'reset'), ''); end;

    local procedure Kept(): Text
    begin
        exit(
          '#1.1:in 1:7c1;did 1:7c0;q 1:7c0;Eq 1:7c0;x 1:7c0;Ec 1:7c0;a OK;n 1:7c0;g 1:7c1;db 1/1;' +
          '#2.2:in 2:7c2;did 2:7c1;q 2:7c1;Eq 2:7c1;x 2:7c1;Ec 2:7c1;a OK;n 2:7c1;g 2:7c2;db 2/3;' +
          '#3.1:in 1:7c3;did 1:7c2;q 1:7c2;Eq 1:7c2;x 1:7c2;Ec 1:7c2;a OK;n 1:7c2;g 1:7c3;db 3/6;' +
          '#3.2:in 2:7c3;did 2:7c2;q 2:7c2;Eq 2:7c2;x 2:7c2;Ec 2:7c2;a OK;n 2:7c2;g 2:7c3;db 3/6;' +
          '#3.3:in 3:7c3;did 3:7c2;q 3:7c2;Eq 3:7c2;x 3:7c2;Ec 3:7c2;a OK;n 3:7c2;g 3:7c3;db 3/6;' +
          '#20.10:in 10:7c20;did 10:7c19;q 10:7c19;Eq 10:7c19;x 10:7c19;Ec 10:7c19;a OK;n 10:7c19;g 10:7c20;db 20/210;' +
          '#20.20:in 20:7c20;did 20:7c19;q 20:7c19;Eq 20:7c19;x 20:7c19;Ec 20:7c19;a OK;n 20:7c19;g 20:7c20;db 20/210;');
    end;

    local procedure Moved(): Text
    begin
        exit(
          '#1.1:in 1:7c1;did 1:7c0;q 0:7c0;Eq 0:7c0;x 0:7c0;Ec 0:7c0;a OK;n 0:7c0;g 0:7c0;db 0/0;' + MovedRows());
    end;

    local procedure MovedReset(): Text
    begin
        exit(
          '#1.1:in 1:7c1;did 1:7c0;q 0:0c0;Eq 0:0c0;x 0:0c0;Ec 0:0c0;a OK;n 0:0c0;g 0:0c0;db 0/0;' + MovedRows());
    end;

    local procedure MovedRows(): Text
    begin
        exit(
          '#2.2:in 2:7c2;did 2:7c1;r1;q 1:7c1;Eq 1:7c1;x 1:7c1;Ec 1:7c1;a OK;n 1:7c1;g 1:7c1;db 1/1;' +
          '#3.1:in 1:7c3;did 1:7c2;r2;q 2:7c2;Eq 2:7c2;x 2:7c2;Ec 2:7c2;a OK;n 2:7c2;g 2:7c2;db 2/5;' +
          '#3.2:in 2:7c3;did 2:7c2;r3;q 3:7c2;Eq 3:7c2;x 3:7c2;Ec 3:7c2;a OK;n 3:7c2;g 3:7c2;db 2/4;' +
          '#3.3:in 3:7c3;did 3:7c2;r2;q 2:7c2;Eq 2:7c2;x 2:7c2;Ec 2:7c2;a OK;n 2:7c2;g 2:7c2;db 2/3;' +
          '#20.10:in 10:7c20;did 10:7c19;r11;q 11:7c19;Eq 11:7c19;x 11:7c19;Ec 11:7c19;a OK;n 11:7c19;g 11:7c19;db 19/200;' +
          '#20.20:in 20:7c20;did 20:7c19;r19;q 19:7c19;Eq 19:7c19;x 19:7c19;Ec 19:7c19;a OK;n 19:7c19;g 19:7c19;db 19/190;');
    end;

    local procedure Stayed(): Text
    begin
        exit(
          '#1.1:in 1:7c1;did 1:7c0;q 1:7c0;Eq 1:7c0;x 1:7c0;Ec 1:7c0;a OK;n 1:7c0;g 1:7c0;db 0/0;' +
          '#2.2:in 2:7c2;did 2:7c1;q 2:7c1;Eq 2:7c1;x 2:7c1;Ec 2:7c1;a OK;n 2:7c1;g 2:7c1;db 1/1;' +
          '#3.1:in 1:7c3;did 1:7c2;q 1:7c2;Eq 1:7c2;x 1:7c2;Ec 1:7c2;a OK;n 1:7c2;g 1:7c2;db 2/5;' +
          '#3.2:in 2:7c3;did 2:7c2;q 2:7c2;Eq 2:7c2;x 2:7c2;Ec 2:7c2;a OK;n 2:7c2;g 2:7c2;db 2/4;' +
          '#3.3:in 3:7c3;did 3:7c2;q 3:7c2;Eq 3:7c2;x 3:7c2;Ec 3:7c2;a OK;n 3:7c2;g 3:7c2;db 2/3;' +
          '#20.10:in 10:7c20;did 10:7c19;q 10:7c19;Eq 10:7c19;x 10:7c19;Ec 10:7c19;a OK;n 10:7c19;g 10:7c19;db 19/200;' +
          '#20.20:in 20:7c20;did 20:7c19;q 20:7c19;Eq 20:7c19;x 20:7c19;Ec 20:7c19;a OK;n 20:7c19;g 20:7c19;db 19/190;');
    end;

    local procedure Bare(): Text
    begin
        exit('#1.1:in 1:7c1;did 1:7c0;a OK;n 0:7c0;g 0:7c0;db 0/0;' + BareRows());
    end;

    local procedure BareReset(): Text
    begin
        exit('#1.1:in 1:7c1;did 1:7c0;a OK;n 0:0c0;g 0:0c0;db 0/0;' + BareRows());
    end;

    local procedure BareRows(): Text
    begin
        exit(
          '#2.2:in 2:7c2;did 2:7c1;a OK;n 1:7c1;g 1:7c1;db 1/1;' +
          '#3.1:in 1:7c3;did 1:7c2;a OK;n 2:7c2;g 2:7c2;db 2/5;' +
          '#3.2:in 2:7c3;did 2:7c2;a OK;n 3:7c2;g 3:7c2;db 2/4;' +
          '#3.3:in 3:7c3;did 3:7c2;a OK;n 2:7c2;g 2:7c2;db 2/3;' +
          '#20.10:in 10:7c20;did 10:7c19;a OK;n 11:7c19;g 11:7c19;db 19/200;' +
          '#20.20:in 20:7c20;did 20:7c19;a OK;n 19:7c19;g 19:7c19;db 19/190;');
    end;

    local procedure BareStayed(): Text
    begin
        exit(
          '#1.1:in 1:7c1;did 1:7c0;a OK;n 1:7c0;g 1:7c0;db 0/0;' +
          '#2.2:in 2:7c2;did 2:7c1;a OK;n 2:7c1;g 2:7c1;db 1/1;' +
          '#3.1:in 1:7c3;did 1:7c2;a OK;n 1:7c2;g 1:7c2;db 2/5;' +
          '#3.2:in 2:7c3;did 2:7c2;a OK;n 2:7c2;g 2:7c2;db 2/4;' +
          '#3.3:in 3:7c3;did 3:7c2;a OK;n 3:7c2;g 3:7c2;db 2/3;' +
          '#20.10:in 10:7c20;did 10:7c19;a OK;n 10:7c19;g 10:7c19;db 19/200;' +
          '#20.20:in 20:7c20;did 20:7c19;a OK;n 20:7c19;g 20:7c19;db 19/190;');
    end;

    // The log of a page without close subscribers, from the log of one with them.
    local procedure NoSubs(Log: Text): Text
    var
        Parts: List of [Text];
        Part: Text;
        Result: Text;
    begin
        Parts := Log.Split(';');
        foreach Part in Parts do
            if (Part <> '') and not Part.StartsWith('Eq ') and not Part.StartsWith('Ec ') then
                Result += Part + ';';
        exit(Result);
    end;

    // A, B, C: the read of OnAfterGetRecord after the delete for rows 1, 2 and 3; First: its second read when
    // GoToKey reached the row.
    local procedure OnRow(A: Text; B: Text; C: Text; First: Text): Text
    begin
        exit(
          '#o1:in 1:7c3;did 1:7c2;' + A + 'a OK;n 2:7c2;g 2:7c2;db 2/5;' +
          '#o2:in 2:7c3;did 2:7c2;' + B + 'a OK;n 3:7c2;g 3:7c2;db 2/4;' +
          '#o3:in 3:7c3;did 3:7c2;' + C + 'a OK;n 2:7c2;g 2:7c2;db 2/3;' +
          '#g1:in 1:7c3;did 1:7c2;' + A + 'a OK;n 2:7c2;g 2:7c2;db 2/5;' +
          '#g2:in 2:7c3;did 2:7c2;' + B + First + 'a OK;n 1:7c2;g 1:7c2;db 2/4;' +
          '#g3:in 3:7c3;did 3:7c2;' + C + First + 'a OK;n 1:7c2;g 1:7c2;db 2/3;');
    end;

    local procedure OnRowNoSubs(): Text
    begin
        exit(
          '#o1:in 1:7c3;did 1:7c2;r2;q 2:7c2;x 2:7c2;a OK;n 2:7c2;g 2:7c2;db 2/5;' +
          '#o2:in 2:7c3;did 2:7c2;r3;q 3:7c2;x 3:7c2;a OK;n 3:7c2;g 3:7c2;db 2/4;' +
          '#o3:in 3:7c3;did 3:7c2;r2;q 2:7c2;x 2:7c2;a OK;n 2:7c2;g 2:7c2;db 2/3;' +
          '#g1:in 1:7c3;did 1:7c2;r2;q 2:7c2;x 2:7c2;a OK;n 2:7c2;g 2:7c2;db 2/5;' +
          '#g2:in 2:7c3;did 2:7c2;r3;r1;q 1:7c2;x 1:7c2;a OK;n 1:7c2;g 1:7c2;db 2/4;' +
          '#g3:in 3:7c3;did 3:7c2;r2;r1;q 1:7c2;x 1:7c2;a OK;n 1:7c2;g 1:7c2;db 2/3;');
    end;

    local procedure SRDatabase(): Text
    begin
        exit(
          '#1.3:in 3:7c5;did 3:7c4;r4;r1;q 1:7c4;Eq 1:7c4;x 1:7c4;Ec 1:7c4;a OK;n 1:7c4;g 1:7c4;db 4/12;' +
          '#2.4:in 4:7c5;did 4:7c4;r5;r2;q 2:7c4;Eq 2:7c4;x 2:7c4;Ec 2:7c4;a OK;n 2:7c4;g 2:7c4;db 4/11;' +
          '#3.1:in 1:7c5;did 1:7c4;r2;r3;q 3:7c4;Eq 3:7c4;x 3:7c4;Ec 3:7c4;a OK;n 3:7c4;g 3:7c4;db 4/14;' +
          '#3.5:in 5:7c5;did 5:7c4;r4;r3;q 3:7c4;Eq 3:7c4;x 3:7c4;Ec 3:7c4;a OK;n 3:7c4;g 3:7c4;db 4/10;' +
          '#4.2:in 2:7c5;did 2:7c4;r3;r4;q 4:7c4;Eq 4:7c4;x 4:7c4;Ec 4:7c4;a OK;n 4:7c4;g 4:7c4;db 4/13;' +
          '#5.2:in 2:7c5;did 2:7c4;r3;r5;q 5:7c4;Eq 5:7c4;x 5:7c4;Ec 5:7c4;a OK;n 5:7c4;g 5:7c4;db 4/13;' +
          '#3.3:in 3:7c5;did 3:7c4;r4;q 4:7c4;Eq 4:7c4;x 4:7c4;Ec 4:7c4;a OK;n 4:7c4;g 4:7c4;db 4/12;');
    end;

    local procedure SRRunObject(): Text
    begin
        exit(
          '#1.3:in 3:7c5;did 3:7c4;r1;q 1:7c4;Eq 1:7c4;x 1:7c4;Ec 1:7c4;a OK;n 1:7c4;g 1:7c4;db 4/12;' +
          '#2.4:in 4:7c5;did 4:7c4;r2;q 2:7c4;Eq 2:7c4;x 2:7c4;Ec 2:7c4;a OK;n 2:7c4;g 2:7c4;db 4/11;' +
          '#3.1:in 1:7c5;did 1:7c4;r3;q 3:7c4;Eq 3:7c4;x 3:7c4;Ec 3:7c4;a OK;n 3:7c4;g 3:7c4;db 4/14;' +
          '#3.5:in 5:7c5;did 5:7c4;r3;q 3:7c4;Eq 3:7c4;x 3:7c4;Ec 3:7c4;a OK;n 3:7c4;g 3:7c4;db 4/10;' +
          '#4.2:in 2:7c5;did 2:7c4;r4;q 4:7c4;Eq 4:7c4;x 4:7c4;Ec 4:7c4;a OK;n 4:7c4;g 4:7c4;db 4/13;' +
          '#5.2:in 2:7c5;did 2:7c4;r5;q 5:7c4;Eq 5:7c4;x 5:7c4;Ec 5:7c4;a OK;n 5:7c4;g 5:7c4;db 4/13;' +
          '#3.3:in 3:7c5;did 3:7c4;q 3:7c4;Eq 3:7c4;x 3:7c4;Ec 3:7c4;a OK;n 3:7c4;g 3:7c4;db 4/12;');
    end;

    local procedure SRSubsOnly(): Text
    begin
        exit(
          '#1.3:in 3:7c5;did 3:7c4;Eq 1:7c4;Ec 1:7c4;a OK;n 1:7c4;g 1:7c4;db 4/12;' +
          '#2.4:in 4:7c5;did 4:7c4;Eq 2:7c4;Ec 2:7c4;a OK;n 2:7c4;g 2:7c4;db 4/11;' +
          '#3.1:in 1:7c5;did 1:7c4;Eq 3:7c4;Ec 3:7c4;a OK;n 3:7c4;g 3:7c4;db 4/14;' +
          '#3.5:in 5:7c5;did 5:7c4;Eq 3:7c4;Ec 3:7c4;a OK;n 3:7c4;g 3:7c4;db 4/10;' +
          '#4.2:in 2:7c5;did 2:7c4;Eq 4:7c4;Ec 4:7c4;a OK;n 4:7c4;g 4:7c4;db 4/13;' +
          '#5.2:in 2:7c5;did 2:7c4;Eq 5:7c4;Ec 5:7c4;a OK;n 5:7c4;g 5:7c4;db 4/13;' +
          '#3.3:in 3:7c5;did 3:7c4;Eq 4:7c4;Ec 4:7c4;a OK;n 4:7c4;g 4:7c4;db 4/12;');
    end;

    local procedure SRTemporary(): Text
    begin
        exit(
          '#1.3:in 3:7c5;did 3:7c4;r1;q 1:7c4;Eq 1:7c4;x 1:7c4;Ec 1:7c4;a OK;n 1:7c4;g 1:7c5;db 5/15;' +
          '#2.4:in 4:7c5;did 4:7c4;r2;q 2:7c4;Eq 2:7c4;x 2:7c4;Ec 2:7c4;a OK;n 2:7c4;g 2:7c5;db 5/15;' +
          '#3.1:in 1:7c5;did 1:7c4;r3;q 3:7c4;Eq 3:7c4;x 3:7c4;Ec 3:7c4;a OK;n 3:7c4;g 3:7c5;db 5/15;' +
          '#3.5:in 5:7c5;did 5:7c4;r3;q 3:7c4;Eq 3:7c4;x 3:7c4;Ec 3:7c4;a OK;n 3:7c4;g 3:7c5;db 5/15;' +
          '#4.2:in 2:7c5;did 2:7c4;r4;q 4:7c4;Eq 4:7c4;x 4:7c4;Ec 4:7c4;a OK;n 4:7c4;g 4:7c5;db 5/15;' +
          '#5.2:in 2:7c5;did 2:7c4;r5;q 5:7c4;Eq 5:7c4;x 5:7c4;Ec 5:7c4;a OK;n 5:7c4;g 5:7c5;db 5/15;' +
          '#3.3:in 3:7c5;did 3:7c4;q 3:7c4;Eq 3:7c4;x 3:7c4;Ec 3:7c4;a OK;n 3:7c4;g 3:7c5;db 5/15;');
    end;

    local procedure Run(Kind: Text; Route: Text; View: Text): Text
    var
        Out: Text;
    begin
        Nav := true;
        Cell(Out, Kind, Route, View, 1, 1);
        Cell(Out, Kind, Route, View, 2, 2);
        Cell(Out, Kind, Route, View, 3, 1);
        Cell(Out, Kind, Route, View, 3, 2);
        Cell(Out, Kind, Route, View, 3, 3);
        Cell(Out, Kind, Route, View, 20, 10);
        Cell(Out, Kind, Route, View, 20, 20);
        exit(Out);
    end;

    local procedure RunOpened(Kind: Text; View: Text): Text
    var
        Out: Text;
        K: Integer;
    begin
        Nav := false;
        for K := 1 to 3 do
            OpenedCell(Out, Kind, View, 'o', K);
        Nav := true;
        for K := 1 to 3 do
            OpenedCell(Out, Kind, View, 'g', K);
        exit(Out);
    end;

    local procedure RunSR(Kind: Text; Route: Text; View: Text): Text
    var
        Out: Text;
    begin
        Nav := true;
        SRCell(Out, Kind, Route, View, 1, 3);
        SRCell(Out, Kind, Route, View, 2, 4);
        SRCell(Out, Kind, Route, View, 3, 1);
        SRCell(Out, Kind, Route, View, 3, 5);
        SRCell(Out, Kind, Route, View, 4, 2);
        SRCell(Out, Kind, Route, View, 5, 2);
        SRCell(Out, Kind, Route, View, 3, 3);
        exit(Out);
    end;

    local procedure Cell(var Out: Text; Kind: Text; Route: Text; View: Text; N: Integer; K: Integer)
    var
        Got: Record "LT GPK Row";
        PT: Page "LT GPK T";
        PTL: Page "LT GPK TL";
        PTC: Page "LT GPK TC";
        PD: Page "LT GPK D";
        PDL: Page "LT GPK DL";
        PDC: Page "LT GPK DC";
        PN: Page "LT GPK N";
        PNL: Page "LT GPK NL";
        PNC: Page "LT GPK NC";
        PB: Page "LT GPK B";
        PBL: Page "LT GPK BL";
        PBC: Page "LT GPK BC";
    begin
        T.Start(Route, View, N, K);
        case Kind of
            'T':
                begin
                    T.Add('a ' + Format(PT.RunModal()));
                    T.Add('n ' + PT.Now());
                    PT.GetRecord(Got);
                end;
            'TL':
                begin
                    T.Add('a ' + Format(PTL.RunModal()));
                    T.Add('n ' + PTL.Now());
                    PTL.GetRecord(Got);
                end;
            'TC':
                begin
                    T.Add('a ' + Format(PTC.RunModal()));
                    T.Add('n ' + PTC.Now());
                    PTC.GetRecord(Got);
                end;
            'D':
                begin
                    T.Add('a ' + Format(PD.RunModal()));
                    T.Add('n ' + PD.Now());
                    PD.GetRecord(Got);
                end;
            'DL':
                begin
                    T.Add('a ' + Format(PDL.RunModal()));
                    T.Add('n ' + PDL.Now());
                    PDL.GetRecord(Got);
                end;
            'DC':
                begin
                    T.Add('a ' + Format(PDC.RunModal()));
                    T.Add('n ' + PDC.Now());
                    PDC.GetRecord(Got);
                end;
            'N':
                begin
                    T.Add('a ' + Format(PN.RunModal()));
                    T.Add('n ' + PN.Now());
                    PN.GetRecord(Got);
                end;
            'NL':
                begin
                    T.Add('a ' + Format(PNL.RunModal()));
                    T.Add('n ' + PNL.Now());
                    PNL.GetRecord(Got);
                end;
            'NC':
                begin
                    T.Add('a ' + Format(PNC.RunModal()));
                    T.Add('n ' + PNC.Now());
                    PNC.GetRecord(Got);
                end;
            'B':
                begin
                    T.Add('a ' + Format(PB.RunModal()));
                    T.Add('n ' + PB.Now());
                    PB.GetRecord(Got);
                end;
            'BL':
                begin
                    T.Add('a ' + Format(PBL.RunModal()));
                    T.Add('n ' + PBL.Now());
                    PBL.GetRecord(Got);
                end;
            'BC':
                begin
                    T.Add('a ' + Format(PBC.RunModal()));
                    T.Add('n ' + PBC.Now());
                    PBC.GetRecord(Got);
                end;
        end;
        T.Add('g ' + T.State(Got));
        T.Add('db ' + T.Db());
        Out += '#' + Format(N) + '.' + Format(K) + ':' + T.Take();
    end;

    local procedure OpenedCell(var Out: Text; Kind: Text; View: Text; How: Text; K: Integer)
    var
        Row: Record "LT GPK Row";
        Got: Record "LT GPK Row";
        PR: Page "LT GPK R";
        PC: Page "LT GPK C";
        PX: Page "LT GPK X";
        PS: Page "LT GPK S";
        PQ: Page "LT GPK Q";
        PQL: Page "LT GPK QL";
        PN: Page "LT GPK N";
    begin
        T.Start('A', View, 3, K);
        if not Nav then
            Row.Get(K)
        else
            Row.FindFirst();
        case Kind of
            'R':
                begin
                    PR.SetRecord(Row);
                    T.Add('a ' + Format(PR.RunModal()));
                    T.Add('n ' + PR.Now());
                    PR.GetRecord(Got);
                end;
            'C':
                begin
                    PC.SetRecord(Row);
                    T.Add('a ' + Format(PC.RunModal()));
                    T.Add('n ' + PC.Now());
                    PC.GetRecord(Got);
                end;
            'X':
                begin
                    PX.SetRecord(Row);
                    T.Add('a ' + Format(PX.RunModal()));
                    T.Add('n ' + PX.Now());
                    PX.GetRecord(Got);
                end;
            'S':
                begin
                    PS.SetRecord(Row);
                    T.Add('a ' + Format(PS.RunModal()));
                    T.Add('n ' + PS.Now());
                    PS.GetRecord(Got);
                end;
            'Q':
                begin
                    PQ.SetRecord(Row);
                    T.Add('a ' + Format(PQ.RunModal()));
                    T.Add('n ' + PQ.Now());
                    PQ.GetRecord(Got);
                end;
            'QL':
                begin
                    PQL.SetRecord(Row);
                    T.Add('a ' + Format(PQL.RunModal()));
                    T.Add('n ' + PQL.Now());
                    PQL.GetRecord(Got);
                end;
            'N':
                begin
                    PN.SetRecord(Row);
                    T.Add('a ' + Format(PN.RunModal()));
                    T.Add('n ' + PN.Now());
                    PN.GetRecord(Got);
                end;
        end;
        T.Add('g ' + T.State(Got));
        T.Add('db ' + T.Db());
        Out += '#' + How + Format(K) + ':' + T.Take();
    end;

    local procedure SRCell(var Out: Text; Kind: Text; Route: Text; View: Text; S: Integer; K: Integer)
    var
        Row: Record "LT GPK Row";
        Got: Record "LT GPK Row";
        PD: Page "LT GPK D";
        PN: Page "LT GPK N";
        PBS: Page "LT GPK BS";
        PT: Page "LT GPK T";
    begin
        T.Start(Route, View, 5, K);
        Row.Get(S);
        case Kind of
            'D':
                begin
                    PD.SetRecord(Row);
                    T.Add('a ' + Format(PD.RunModal()));
                    T.Add('n ' + PD.Now());
                    PD.GetRecord(Got);
                end;
            'N':
                begin
                    PN.SetRecord(Row);
                    T.Add('a ' + Format(PN.RunModal()));
                    T.Add('n ' + PN.Now());
                    PN.GetRecord(Got);
                end;
            'BS':
                begin
                    PBS.SetRecord(Row);
                    T.Add('a ' + Format(PBS.RunModal()));
                    T.Add('n ' + PBS.Now());
                    PBS.GetRecord(Got);
                end;
            'T':
                begin
                    PT.SetRecord(Row);
                    T.Add('a ' + Format(PT.RunModal()));
                    T.Add('n ' + PT.Now());
                    PT.GetRecord(Got);
                end;
        end;
        T.Add('g ' + T.State(Got));
        T.Add('db ' + T.Db());
        Out += '#' + Format(S) + '.' + Format(K) + ':' + T.Take();
    end;

    [ModalPageHandler]
    procedure HT(var P: TestPage "LT GPK T")
    begin
        P.GoToKey(T.Position());
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HTL(var P: TestPage "LT GPK TL")
    begin
        P.GoToKey(T.Position());
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HTC(var P: TestPage "LT GPK TC")
    begin
        P.GoToKey(T.Position());
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HD(var P: TestPage "LT GPK D")
    begin
        P.GoToKey(T.Position());
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HDL(var P: TestPage "LT GPK DL")
    begin
        P.GoToKey(T.Position());
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HDC(var P: TestPage "LT GPK DC")
    begin
        P.GoToKey(T.Position());
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;

    // HN also serves the pages opened on their row, where Nav is false.
    [ModalPageHandler]
    procedure HN(var P: TestPage "LT GPK N")
    begin
        if Nav then
            P.GoToKey(T.Position());
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HNL(var P: TestPage "LT GPK NL")
    begin
        P.GoToKey(T.Position());
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HNC(var P: TestPage "LT GPK NC")
    begin
        P.GoToKey(T.Position());
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HB(var P: TestPage "LT GPK B")
    begin
        P.GoToKey(T.Position());
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HBL(var P: TestPage "LT GPK BL")
    begin
        P.GoToKey(T.Position());
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HBC(var P: TestPage "LT GPK BC")
    begin
        P.GoToKey(T.Position());
        if T.RouteName() = 'R' then
            P.DelR.Invoke()
        else
            P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HR(var P: TestPage "LT GPK R")
    begin
        if Nav then
            P.GoToKey(T.Position());
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HC(var P: TestPage "LT GPK C")
    begin
        if Nav then
            P.GoToKey(T.Position());
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HX(var P: TestPage "LT GPK X")
    begin
        if Nav then
            P.GoToKey(T.Position());
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HS(var P: TestPage "LT GPK S")
    begin
        if Nav then
            P.GoToKey(T.Position());
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HQ(var P: TestPage "LT GPK Q")
    begin
        if Nav then
            P.GoToKey(T.Position());
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HQL(var P: TestPage "LT GPK QL")
    begin
        if Nav then
            P.GoToKey(T.Position());
        P.DelA.Invoke();
    end;

    [ModalPageHandler]
    procedure HBS(var P: TestPage "LT GPK BS")
    begin
        P.GoToKey(T.Position());
        P.DelA.Invoke();
    end;
}
