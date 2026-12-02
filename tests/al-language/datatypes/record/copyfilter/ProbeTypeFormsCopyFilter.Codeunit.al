// Probe: Evaluate/Format of enums and DateFormula, InitValue of a DateFormula, Clear, CopyFilter, TableFilter,
// Format(Record) with FlowFilter / unloaded Blob, arrays of Option, ClientType and ExecutionMode members.
codeunit 56989 "Probe Type Forms CopyFilter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CopyFilter_InsideFilterGroupTwo_AndAcrossFieldTypes()
    var
        Src: Record "Probe Ty Row";
        Dst: Record "Probe Ty Row";
        Observer: Codeunit "Probe Observer";
    begin
        Src.SetFilter(CodeF, 'A*|B1');
        Src.FilterGroup(2);
        Src.SetFilter(CodeF, '<>Z');
        Src.FilterGroup(0);
        Dst.SetFilter(TextF, 'old');
        asserterror Src.CopyFilter(CodeF, Dst.TextF);
        Observer.ObserveError('group0CodeToText_error');
        Observer.Observe('group0CodeToText', Dst.GetFilter(TextF));
        Dst.FilterGroup(2);
        Observer.Observe('dstGroup2AfterGroup0Copy', Dst.GetFilter(TextF));
        Dst.FilterGroup(0);
        Src.FilterGroup(2);
        Dst.Reset();
        Src.CopyFilter(CodeF, Dst.CodeF);
        Observer.Observe('srcInGroup2_copyToDstGroup0', Dst.GetFilter(CodeF));
        Src.FilterGroup(0);
        Src.Reset();
        Dst.SetFilter(CodeF, 'X');
        Src.CopyFilter(CodeF, Dst.CodeF);
        Observer.Observe('unfilteredSrcClearsDst', '[' + Dst.GetFilter(CodeF) + ']');
        Observer.Expect('group0CodeToText_error|text', 'The type of the constant must be compatible with that of the TextF field, and the length of the constant must not exceed the length of the field.\\Type: Text <-- Code\Field: TextF <-- CodeF\Table: Probe Ty Row');
        Observer.Expect('group0CodeToText_error|code', 'NCLCSRTS:TableEqualValue');
        Observer.Expect('group0CodeToText', 'old');
        Observer.Expect('dstGroup2AfterGroup0Copy', '');
        Observer.Expect('srcInGroup2_copyToDstGroup0', '<>Z');
        Observer.Expect('unfilteredSrcClearsDst', '[]');
        Observer.Verify();
    end;
}
