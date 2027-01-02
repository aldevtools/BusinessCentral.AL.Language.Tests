// Which printer subscribers BC calls when one binds or unbinds another during the name or tray event (al-runner 12693).
// Measured on BC 28.5. Test names: <binder><event>_<bound during it>. Binders: sl static, il static SingleInstance,
// mb manual, sh static behind mb and MT. F is OnAfterGetPrinterName, TF OnAfterGetPaperTrayForReport.
// Not measured: two static subscribers of one codeunit, a subscriber bound by one that was itself bound during the event.
codeunit 52311 "Test PNS Static"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Go(Who: Text; Ev: Text; Target: Text; Unbind: Boolean; Expected: Text)
    var
        Row: Record "PNT Row";
        L: Codeunit "PNS Log";
        MB: Codeunit "PNS MB";
        Actual: Text;
    begin
        L.UnbindAll();
        Row.DeleteAll();
        Row.No := 1;
        Row.Insert();
        BindSubscription(MB);
        L.Setup(Who, Ev, Target, Unbind);
        Report.Run(Report::"PNS Rdlc", false);
        Actual := L.Take();
        L.UnbindAll();
        UnbindSubscription(MB);
        if Expected <> Actual then
            Error('expected %1, got %2', Expected, Actual);
    end;

    [Test] procedure base_F() begin Go('', 'F', '', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
    [Test] procedure slF_TL() begin Go('sl', 'F', 'TL', false, 'sl.F;il.F;mb.F;sh.F;TL.TF;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
    [Test] procedure slF_MT() begin Go('sl', 'F', 'MT', false, 'sl.F;il.F;mb.F;MT.F;sh.F;sl.TF;il.TF;mb.TF;MT.TF;sh.TF;PRE'); end;
    [Test] procedure slF_TH() begin Go('sl', 'F', 'TH', false, 'sl.F;il.F;mb.F;sh.F;TH.F;sl.TF;il.TF;mb.TF;sh.TF;TH.TF;PRE'); end;
    [Test] procedure ilF_TL() begin Go('il', 'F', 'TL', false, 'sl.F;il.F;mb.F;sh.F;TL.TF;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
    [Test] procedure ilF_MT() begin Go('il', 'F', 'MT', false, 'sl.F;il.F;mb.F;MT.F;sh.F;sl.TF;il.TF;mb.TF;MT.TF;sh.TF;PRE'); end;
    [Test] procedure ilF_TH() begin Go('il', 'F', 'TH', false, 'sl.F;il.F;mb.F;sh.F;TH.F;sl.TF;il.TF;mb.TF;sh.TF;TH.TF;PRE'); end;
    [Test] procedure mbF_TL() begin Go('mb', 'F', 'TL', false, 'sl.F;il.F;mb.F;sh.F;TL.TF;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
    [Test] procedure mbF_MT() begin Go('mb', 'F', 'MT', false, 'sl.F;il.F;mb.F;MT.F;sh.F;sl.TF;il.TF;mb.TF;MT.TF;sh.TF;PRE'); end;
    [Test] procedure mbF_TH() begin Go('mb', 'F', 'TH', false, 'sl.F;il.F;mb.F;sh.F;TH.F;sl.TF;il.TF;mb.TF;sh.TF;TH.TF;PRE'); end;
    [Test] procedure shF_TL() begin Go('sh', 'F', 'TL', false, 'sl.F;il.F;mb.F;sh.F;TL.TF;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
    [Test] procedure shF_MT() begin Go('sh', 'F', 'MT', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;MT.TF;sh.TF;PRE'); end;
    [Test] procedure shF_TH() begin Go('sh', 'F', 'TH', false, 'sl.F;il.F;mb.F;sh.F;TH.F;sl.TF;il.TF;mb.TF;sh.TF;TH.TF;PRE'); end;
    [Test] procedure slTF_TL() begin Go('sl', 'TF', 'TL', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
    [Test] procedure slTF_MT() begin Go('sl', 'TF', 'MT', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;MT.TF;sh.TF;PRE'); end;
    [Test] procedure slTF_TH() begin Go('sl', 'TF', 'TH', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;TH.TF;PRE'); end;
    [Test] procedure ilTF_TL() begin Go('il', 'TF', 'TL', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
    [Test] procedure ilTF_MT() begin Go('il', 'TF', 'MT', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;MT.TF;sh.TF;PRE'); end;
    [Test] procedure ilTF_TH() begin Go('il', 'TF', 'TH', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;TH.TF;PRE'); end;
    [Test] procedure mbTF_TL() begin Go('mb', 'TF', 'TL', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
    [Test] procedure mbTF_MT() begin Go('mb', 'TF', 'MT', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;MT.TF;sh.TF;PRE'); end;
    [Test] procedure mbTF_TH() begin Go('mb', 'TF', 'TH', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;TH.TF;PRE'); end;
    [Test] procedure shTF_TL() begin Go('sh', 'TF', 'TL', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
    [Test] procedure shTF_MT() begin Go('sh', 'TF', 'MT', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
    [Test] procedure shTF_TH() begin Go('sh', 'TF', 'TH', false, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;TH.TF;PRE'); end;
    [Test] procedure unbind_slF_MT() begin Go('sl', 'F', 'MT', true, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
    [Test] procedure unbind_ilF_MT() begin Go('il', 'F', 'MT', true, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
    [Test] procedure unbind_mbF_MT() begin Go('mb', 'F', 'MT', true, 'sl.F;il.F;mb.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
    [Test] procedure unbind_slTF_MT() begin Go('sl', 'TF', 'MT', true, 'sl.F;il.F;mb.F;MT.F;sh.F;sl.TF;il.TF;mb.TF;sh.TF;PRE'); end;
}
