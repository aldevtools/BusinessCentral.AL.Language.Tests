// Which read at company open starts the transaction, for more kinds of tables, large results and a reader in OnAfterInitialization.
// The method of a cell is that of "LT CTX Server Cache Tests" (99504): an optional earlier read in this session, then a new session in
// which XApp A does the later read and a subscriber sets TransactionType::Update. ok = the set succeeds, R = it raises
// DB:CannotChangeTransactionType. For a platform or virtual table only ok or R is asserted.
// Reads: CN Count, IE IsEmpty, GT Get, FF FindFirst, FL FindLast, FD Find('-'), FS FindSet, FN FindSet and Next to the end.
// END = an earlier FindSet read to its end, HALF = one stopped after 500 rows. A FindSet read to its end is kept up to 1024 rows,
// whatever the width of a row (the W cells have ten more filled Text[100] fields).
// FILT = the later read has one more filter than the earlier one. AGAIN = the same read was done before. TWICE = the read is done twice.
// Not asserted: the unfiltered reads and real keys of Company, User, "Tenant Media" and "Company Information": what the server
// already holds of them depends on what ran before.
// BC result: measured on BC 28.5 and 29.0 as a standalone app.
// BC 28 and later only, for the reason given in CtxCompanyOpenTxnTests.al.
#if BC28PLUS
codeunit 99506 "LT CTX Table Kind Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Ops: Codeunit "LT CTX XA Kind Ops";

    local procedure Add(var Answers: Text; Answer: Text)
    begin
        if Answers <> '' then
            Answers += ' ';
        Answers += Answer;
    end;

    local procedure Prepare(N: Integer; Earlier: Boolean): Boolean
    begin
        Ops.Seed(N);
        Commit();
        if Earlier then begin
            ClearLastError();
            if not TryEarlier(N) then
                exit(false);
            Commit();
            if TryDefaultType() then;
        end;
        exit(true);
    end;

    [TryFunction]
    local procedure TryEarlier(N: Integer)
    var
        Res: Text;
    begin
        Ops.Early(N, Res);
    end;

    [TryFunction]
    local procedure TryDefaultType()
    begin
        CurrentTransactionType(TransactionType::UpdateNoLocks);
    end;

    // value:ok or value:R; anything else is returned whole behind a question mark.
    local procedure Answer(Val: Text; Op: Text): Text
    var
        Read: Text;
        P: Integer;
    begin
        P := Val.IndexOf(Op + '=');
        if P = 0 then
            exit('?' + CopyStr(Val, 1, 150));
        Read := Val.Substring(P + StrLen(Op) + 1);
        Read := Read.Substring(1, Read.IndexOf(';') - 1);
        if Val.Contains(' TXU=ok') then
            exit(Read + ':ok');
        if Val.Contains(' TXU=E:DB:CannotChangeTransactionType') then
            exit(Read + ':R');
        exit('?' + CopyStr(Val, 1, 150));
    end;

    local procedure Cell(N: Integer; Earlier: Boolean; Mode: Text): Text
    var
        Cells: Codeunit "LT CTX Cell";
        Op: Text;
        Val: Text;
    begin
        if not Prepare(N, Earlier) then
            exit('?earlier:' + CopyStr(GetLastErrorText(), 1, 120));
        Op := 'PL:' + Format(N);
        case Mode of
            'pair':
                Val := Cells.Measure(Op, 'TXU', '', '', '');
            'init':
                Val := Cells.MeasureInit(Op, 'TXU', '');
            'initopen':
                Val := Cells.MeasureInit(Op, '', 'TXU');
            'fn':
                exit(SetterAnswer(Cells.Measure(Op, 'TXUX', '', '', '')));
            'initfn':
                exit(SetterAnswer(Cells.MeasureInit(Op, 'TXUX', '')));
            'st':
                begin
                    Cells.StatementForm();
                    exit(SetterAnswer(Cells.Measure(Op, 'TXUX', '', '', '')));
                end;
            'initst':
                begin
                    Cells.StatementForm();
                    exit(SetterAnswer(Cells.MeasureInit(Op, 'TXUX', '')));
                end;
        end;
        exit(Answer(Val, Op));
    end;

    // The answer of a cell whose setter does not catch its error. ran = the session ran and the set succeeded. For the statement form of
    // StartSession the error text is kept from the quoted message to the AL stack trace, without the company name before it.
    local procedure SetterAnswer(Val: Text): Text
    var
        P: Integer;
        Q: Integer;
    begin
        if Val.Contains(' TXUX=ok') then
            exit('ran');
        P := Val.IndexOf('the following error occurred:');
        Q := Val.IndexOf('AL stack trace');
        if (not Val.StartsWith('statement raised ')) or (P = 0) or (Q < P) or (not Val.Contains('While opening company')) then
            exit(Val);
        exit('statement raised: ' + Val.Substring(P, Q - P));
    end;

    // Keeps only ok or R of a value:ok answer: what a platform or virtual table returns depends on the database.
    local procedure After(Answer: Text): Text
    begin
        if Answer.StartsWith('?') then
            exit(Answer);
        exit(Answer.Substring(Answer.LastIndexOf(':') + 1));
    end;

    [Test]
    procedure Kind_AUTO()
    var
        Answers: Text;
    begin
        Add(Answers, 'AUTO_CN=' + Cell(309, false, 'pair'));
        Add(Answers, 'AUTO_FF=' + Cell(310, false, 'pair'));
        Add(Answers, 'AUTO_IE=' + Cell(311, false, 'pair'));
        Add(Answers, 'AUTO_GT=' + Cell(312, false, 'pair'));
        Add(Answers, 'AUTO_CN_AGAIN=' + Cell(313, true, 'pair'));
        Add(Answers, 'AUTO_FF_AGAIN=' + Cell(314, true, 'pair'));
        Add(Answers, 'AUTO_IE_AGAIN=' + Cell(315, true, 'pair'));
        Add(Answers, 'AUTO_GT_AGAIN=' + Cell(316, true, 'pair'));
        Add(Answers, 'AUTO_CN_FILT=' + Cell(317, true, 'pair'));
        Add(Answers, 'AUTO_FF_FILT=' + Cell(318, true, 'pair'));
        Add(Answers, 'AUTO_IE_FILT=' + Cell(319, true, 'pair'));
        Add(Answers, 'AUTO_GT_FILT=' + Cell(320, true, 'pair'));
        Observer.Observe('Kind_AUTO', Answers);
        Observer.Expect('Kind_AUTO', 'AUTO_CN=1:R AUTO_FF=true:R AUTO_IE=false:R AUTO_GT=true:R AUTO_CN_AGAIN=1:ok AUTO_FF_AGAIN=true:ok AUTO_IE_AGAIN=false:ok AUTO_GT_AGAIN=true:ok AUTO_CN_FILT=1:R AUTO_FF_FILT=true:R AUTO_IE_FILT=false:R AUTO_GT_FILT=true:ok');
        Observer.Verify();
    end;

    [Test]
    procedure Kind_DPC()
    var
        Answers: Text;
    begin
        Add(Answers, 'DPC_CN=' + Cell(321, false, 'pair'));
        Add(Answers, 'DPC_FF=' + Cell(322, false, 'pair'));
        Add(Answers, 'DPC_IE=' + Cell(323, false, 'pair'));
        Add(Answers, 'DPC_GT=' + Cell(324, false, 'pair'));
        Add(Answers, 'DPC_CN_AGAIN=' + Cell(325, true, 'pair'));
        Add(Answers, 'DPC_FF_AGAIN=' + Cell(326, true, 'pair'));
        Add(Answers, 'DPC_IE_AGAIN=' + Cell(327, true, 'pair'));
        Add(Answers, 'DPC_GT_AGAIN=' + Cell(328, true, 'pair'));
        Add(Answers, 'DPC_CN_FILT=' + Cell(329, true, 'pair'));
        Add(Answers, 'DPC_FF_FILT=' + Cell(330, true, 'pair'));
        Add(Answers, 'DPC_IE_FILT=' + Cell(331, true, 'pair'));
        Add(Answers, 'DPC_GT_FILT=' + Cell(332, true, 'pair'));
        Observer.Observe('Kind_DPC', Answers);
        Observer.Expect('Kind_DPC', 'DPC_CN=1:R DPC_FF=true:R DPC_IE=false:R DPC_GT=true:R DPC_CN_AGAIN=1:ok DPC_FF_AGAIN=true:ok DPC_IE_AGAIN=false:ok DPC_GT_AGAIN=true:ok DPC_CN_FILT=1:R DPC_FF_FILT=true:R DPC_IE_FILT=false:R DPC_GT_FILT=true:ok');
        Observer.Verify();
    end;

    [Test]
    procedure Kind_EXT()
    var
        Answers: Text;
    begin
        Add(Answers, 'EXT_CN=' + Cell(333, false, 'pair'));
        Add(Answers, 'EXT_FF=' + Cell(334, false, 'pair'));
        Add(Answers, 'EXT_IE=' + Cell(335, false, 'pair'));
        Add(Answers, 'EXT_GT=' + Cell(336, false, 'pair'));
        Add(Answers, 'EXT_CN_AGAIN=' + Cell(337, true, 'pair'));
        Add(Answers, 'EXT_FF_AGAIN=' + Cell(338, true, 'pair'));
        Add(Answers, 'EXT_IE_AGAIN=' + Cell(339, true, 'pair'));
        Add(Answers, 'EXT_GT_AGAIN=' + Cell(340, true, 'pair'));
        Add(Answers, 'EXT_CN_FILT=' + Cell(341, true, 'pair'));
        Add(Answers, 'EXT_FF_FILT=' + Cell(342, true, 'pair'));
        Add(Answers, 'EXT_IE_FILT=' + Cell(343, true, 'pair'));
        Add(Answers, 'EXT_GT_FILT=' + Cell(344, true, 'pair'));
        Observer.Observe('Kind_EXT', Answers);
        Observer.Expect('Kind_EXT', 'EXT_CN=1:R EXT_FF=true:R EXT_IE=false:R EXT_GT=true:R EXT_CN_AGAIN=1:ok EXT_FF_AGAIN=true:ok EXT_IE_AGAIN=false:ok EXT_GT_AGAIN=true:ok EXT_CN_FILT=1:R EXT_FF_FILT=true:R EXT_IE_FILT=false:R EXT_GT_FILT=true:ok');
        Observer.Verify();
    end;

    [Test]
    procedure Kind_FLOW()
    var
        Answers: Text;
    begin
        Add(Answers, 'FLOW_CN=' + Cell(345, false, 'pair'));
        Add(Answers, 'FLOW_FF=' + Cell(346, false, 'pair'));
        Add(Answers, 'FLOW_IE=' + Cell(347, false, 'pair'));
        Add(Answers, 'FLOW_GT=' + Cell(348, false, 'pair'));
        Add(Answers, 'FLOW_CN_AGAIN=' + Cell(349, true, 'pair'));
        Add(Answers, 'FLOW_FF_AGAIN=' + Cell(350, true, 'pair'));
        Add(Answers, 'FLOW_IE_AGAIN=' + Cell(351, true, 'pair'));
        Add(Answers, 'FLOW_GT_AGAIN=' + Cell(352, true, 'pair'));
        Add(Answers, 'FLOW_CN_FILT=' + Cell(353, true, 'pair'));
        Add(Answers, 'FLOW_FF_FILT=' + Cell(354, true, 'pair'));
        Add(Answers, 'FLOW_IE_FILT=' + Cell(355, true, 'pair'));
        Add(Answers, 'FLOW_GT_FILT=' + Cell(356, true, 'pair'));
        Observer.Observe('Kind_FLOW', Answers);
        Observer.Expect('Kind_FLOW', 'FLOW_CN=1:R FLOW_FF=true:R FLOW_IE=false:R FLOW_GT=true:R FLOW_CN_AGAIN=1:ok FLOW_FF_AGAIN=true:ok FLOW_IE_AGAIN=false:ok FLOW_GT_AGAIN=true:ok FLOW_CN_FILT=1:R FLOW_FF_FILT=true:R FLOW_IE_FILT=false:R FLOW_GT_FILT=true:ok');
        Observer.Verify();
    end;

    [Test]
    procedure Kind_BLOB()
    var
        Answers: Text;
    begin
        Add(Answers, 'BLOB_CN=' + Cell(357, false, 'pair'));
        Add(Answers, 'BLOB_FF=' + Cell(358, false, 'pair'));
        Add(Answers, 'BLOB_IE=' + Cell(359, false, 'pair'));
        Add(Answers, 'BLOB_GT=' + Cell(360, false, 'pair'));
        Add(Answers, 'BLOB_CN_AGAIN=' + Cell(361, true, 'pair'));
        Add(Answers, 'BLOB_FF_AGAIN=' + Cell(362, true, 'pair'));
        Add(Answers, 'BLOB_IE_AGAIN=' + Cell(363, true, 'pair'));
        Add(Answers, 'BLOB_GT_AGAIN=' + Cell(364, true, 'pair'));
        Add(Answers, 'BLOB_CN_FILT=' + Cell(365, true, 'pair'));
        Add(Answers, 'BLOB_FF_FILT=' + Cell(366, true, 'pair'));
        Add(Answers, 'BLOB_IE_FILT=' + Cell(367, true, 'pair'));
        Add(Answers, 'BLOB_GT_FILT=' + Cell(368, true, 'pair'));
        Observer.Observe('Kind_BLOB', Answers);
        Observer.Expect('Kind_BLOB', 'BLOB_CN=1:R BLOB_FF=true:R BLOB_IE=false:R BLOB_GT=true:R BLOB_CN_AGAIN=1:ok BLOB_FF_AGAIN=true:ok BLOB_IE_AGAIN=false:ok BLOB_GT_AGAIN=true:ok BLOB_CN_FILT=1:R BLOB_FF_FILT=true:R BLOB_IE_FILT=false:R BLOB_GT_FILT=true:ok');
        Observer.Verify();
    end;

    [Test]
    procedure Kind_TEMP()
    var
        Answers: Text;
    begin
        Add(Answers, 'TEMP_CN=' + Cell(369, false, 'pair'));
        Add(Answers, 'TEMP_FF=' + Cell(370, false, 'pair'));
        Add(Answers, 'TEMP_IE=' + Cell(371, false, 'pair'));
        Add(Answers, 'TEMP_GT=' + Cell(372, false, 'pair'));
        Add(Answers, 'TEMP_CN_AGAIN=' + Cell(373, true, 'pair'));
        Add(Answers, 'TEMP_FF_AGAIN=' + Cell(374, true, 'pair'));
        Add(Answers, 'TEMP_IE_AGAIN=' + Cell(375, true, 'pair'));
        Add(Answers, 'TEMP_GT_AGAIN=' + Cell(376, true, 'pair'));
        Add(Answers, 'TEMP_CN_FILT=' + Cell(377, true, 'pair'));
        Add(Answers, 'TEMP_FF_FILT=' + Cell(378, true, 'pair'));
        Add(Answers, 'TEMP_IE_FILT=' + Cell(379, true, 'pair'));
        Add(Answers, 'TEMP_GT_FILT=' + Cell(380, true, 'pair'));
        Observer.Observe('Kind_TEMP', Answers);
        Observer.Expect('Kind_TEMP', 'TEMP_CN=0:ok TEMP_FF=false:ok TEMP_IE=true:ok TEMP_GT=false:ok TEMP_CN_AGAIN=0:ok TEMP_FF_AGAIN=false:ok TEMP_IE_AGAIN=true:ok TEMP_GT_AGAIN=false:ok TEMP_CN_FILT=0:ok TEMP_FF_FILT=false:ok TEMP_IE_FILT=true:ok TEMP_GT_FILT=false:ok');
        Observer.Verify();
    end;

    [Test]
    procedure Kind_SIFT()
    var
        Answers: Text;
    begin
        Add(Answers, 'SIFT_CN=' + Cell(381, false, 'pair'));
        Add(Answers, 'SIFT_FF=' + Cell(382, false, 'pair'));
        Add(Answers, 'SIFT_IE=' + Cell(383, false, 'pair'));
        Add(Answers, 'SIFT_GT=' + Cell(384, false, 'pair'));
        Add(Answers, 'SIFT_CN_AGAIN=' + Cell(385, true, 'pair'));
        Add(Answers, 'SIFT_FF_AGAIN=' + Cell(386, true, 'pair'));
        Add(Answers, 'SIFT_IE_AGAIN=' + Cell(387, true, 'pair'));
        Add(Answers, 'SIFT_GT_AGAIN=' + Cell(388, true, 'pair'));
        Add(Answers, 'SIFT_CN_FILT=' + Cell(389, true, 'pair'));
        Add(Answers, 'SIFT_FF_FILT=' + Cell(390, true, 'pair'));
        Add(Answers, 'SIFT_IE_FILT=' + Cell(391, true, 'pair'));
        Add(Answers, 'SIFT_GT_FILT=' + Cell(392, true, 'pair'));
        Observer.Observe('Kind_SIFT', Answers);
        Observer.Expect('Kind_SIFT', 'SIFT_CN=1:R SIFT_FF=true:R SIFT_IE=false:R SIFT_GT=true:R SIFT_CN_AGAIN=1:ok SIFT_FF_AGAIN=true:ok SIFT_IE_AGAIN=false:ok SIFT_GT_AGAIN=true:ok SIFT_CN_FILT=1:R SIFT_FF_FILT=true:R SIFT_IE_FILT=false:R SIFT_GT_FILT=true:ok');
        Observer.Verify();
    end;

    [Test]
    procedure TableRaw_INT()
    var
        Answers: Text;
    begin
        Add(Answers, 'RAW_INT_FF=' + After(Cell(393, false, 'pair')));
        Add(Answers, 'RAW_INT_FF_AGAIN=' + After(Cell(394, true, 'pair')));
        Add(Answers, 'RAW_INT_FF_FILT=' + After(Cell(395, true, 'pair')));
        Add(Answers, 'RAW_INT_IE=' + After(Cell(396, false, 'pair')));
        Add(Answers, 'RAW_INT_IE_AGAIN=' + After(Cell(397, true, 'pair')));
        Add(Answers, 'RAW_INT_IE_FILT=' + After(Cell(398, true, 'pair')));
        Add(Answers, 'RAW_INT_GT=' + After(Cell(399, false, 'pair')));
        Add(Answers, 'RAW_INT_GT_AGAIN=' + After(Cell(400, true, 'pair')));
        Add(Answers, 'RAW_INT_GT_FILT=' + After(Cell(401, true, 'pair')));
        Observer.Observe('TableRaw_INT', Answers);
        Observer.Expect('TableRaw_INT', 'RAW_INT_FF=ok RAW_INT_FF_AGAIN=ok RAW_INT_FF_FILT=ok RAW_INT_IE=ok RAW_INT_IE_AGAIN=ok RAW_INT_IE_FILT=ok RAW_INT_GT=ok RAW_INT_GT_AGAIN=ok RAW_INT_GT_FILT=ok');
        Observer.Verify();
    end;

    [Test]
    procedure Table_INT()
    var
        Answers: Text;
    begin
        Add(Answers, 'OWN_INT_CN=' + After(Cell(402, false, 'pair')));
        Add(Answers, 'OWN_INT_CN_AGAIN=' + After(Cell(403, true, 'pair')));
        Add(Answers, 'OWN_INT_CN_FILT=' + After(Cell(404, true, 'pair')));
        Add(Answers, 'OWN_INT_FF=' + After(Cell(405, false, 'pair')));
        Add(Answers, 'OWN_INT_FF_AGAIN=' + After(Cell(406, true, 'pair')));
        Add(Answers, 'OWN_INT_FF_FILT=' + After(Cell(407, true, 'pair')));
        Add(Answers, 'OWN_INT_IE=' + After(Cell(408, false, 'pair')));
        Add(Answers, 'OWN_INT_IE_AGAIN=' + After(Cell(409, true, 'pair')));
        Add(Answers, 'OWN_INT_IE_FILT=' + After(Cell(410, true, 'pair')));
        Add(Answers, 'OWN_INT_GT=' + After(Cell(411, false, 'pair')));
        Add(Answers, 'OWN_INT_GT_AGAIN=' + After(Cell(412, true, 'pair')));
        Add(Answers, 'OWN_INT_GT_FILT=' + After(Cell(413, true, 'pair')));
        Observer.Observe('Table_INT', Answers);
        Observer.Expect('Table_INT', 'OWN_INT_CN=ok OWN_INT_CN_AGAIN=ok OWN_INT_CN_FILT=ok OWN_INT_FF=ok OWN_INT_FF_AGAIN=ok OWN_INT_FF_FILT=ok OWN_INT_IE=ok OWN_INT_IE_AGAIN=ok OWN_INT_IE_FILT=ok OWN_INT_GT=ok OWN_INT_GT_AGAIN=ok OWN_INT_GT_FILT=ok');
        Observer.Verify();
    end;

    [Test]
    procedure TableRaw_DATE()
    var
        Answers: Text;
    begin
        Add(Answers, 'RAW_DATE_FF=' + After(Cell(414, false, 'pair')));
        Add(Answers, 'RAW_DATE_FF_AGAIN=' + After(Cell(415, true, 'pair')));
        Add(Answers, 'RAW_DATE_FF_FILT=' + After(Cell(416, true, 'pair')));
        Add(Answers, 'RAW_DATE_IE=' + After(Cell(417, false, 'pair')));
        Add(Answers, 'RAW_DATE_IE_AGAIN=' + After(Cell(418, true, 'pair')));
        Add(Answers, 'RAW_DATE_IE_FILT=' + After(Cell(419, true, 'pair')));
        Add(Answers, 'RAW_DATE_GT=' + After(Cell(420, false, 'pair')));
        Add(Answers, 'RAW_DATE_GT_AGAIN=' + After(Cell(421, true, 'pair')));
        Add(Answers, 'RAW_DATE_GT_FILT=' + After(Cell(422, true, 'pair')));
        Observer.Observe('TableRaw_DATE', Answers);
        Observer.Expect('TableRaw_DATE', 'RAW_DATE_FF=ok RAW_DATE_FF_AGAIN=ok RAW_DATE_FF_FILT=ok RAW_DATE_IE=ok RAW_DATE_IE_AGAIN=ok RAW_DATE_IE_FILT=ok RAW_DATE_GT=ok RAW_DATE_GT_AGAIN=ok RAW_DATE_GT_FILT=ok');
        Observer.Verify();
    end;

    [Test]
    procedure Table_DATE()
    var
        Answers: Text;
    begin
        Add(Answers, 'OWN_DATE_CN=' + After(Cell(423, false, 'pair')));
        Add(Answers, 'OWN_DATE_CN_AGAIN=' + After(Cell(424, true, 'pair')));
        Add(Answers, 'OWN_DATE_CN_FILT=' + After(Cell(425, true, 'pair')));
        Add(Answers, 'OWN_DATE_FF=' + After(Cell(426, false, 'pair')));
        Add(Answers, 'OWN_DATE_FF_AGAIN=' + After(Cell(427, true, 'pair')));
        Add(Answers, 'OWN_DATE_FF_FILT=' + After(Cell(428, true, 'pair')));
        Add(Answers, 'OWN_DATE_IE=' + After(Cell(429, false, 'pair')));
        Add(Answers, 'OWN_DATE_IE_AGAIN=' + After(Cell(430, true, 'pair')));
        Add(Answers, 'OWN_DATE_IE_FILT=' + After(Cell(431, true, 'pair')));
        Add(Answers, 'OWN_DATE_GT=' + After(Cell(432, false, 'pair')));
        Add(Answers, 'OWN_DATE_GT_AGAIN=' + After(Cell(433, true, 'pair')));
        Add(Answers, 'OWN_DATE_GT_FILT=' + After(Cell(434, true, 'pair')));
        Observer.Observe('Table_DATE', Answers);
        Observer.Expect('Table_DATE', 'OWN_DATE_CN=ok OWN_DATE_CN_AGAIN=ok OWN_DATE_CN_FILT=ok OWN_DATE_FF=ok OWN_DATE_FF_AGAIN=ok OWN_DATE_FF_FILT=ok OWN_DATE_IE=ok OWN_DATE_IE_AGAIN=ok OWN_DATE_IE_FILT=ok OWN_DATE_GT=ok OWN_DATE_GT_AGAIN=ok OWN_DATE_GT_FILT=ok');
        Observer.Verify();
    end;

    [Test]
    procedure TableRaw_FIELD()
    var
        Answers: Text;
    begin
        Add(Answers, 'RAW_FIELD_CN=' + After(Cell(435, false, 'pair')));
        Add(Answers, 'RAW_FIELD_CN_AGAIN=' + After(Cell(436, true, 'pair')));
        Add(Answers, 'RAW_FIELD_CN_FILT=' + After(Cell(437, true, 'pair')));
        Add(Answers, 'RAW_FIELD_FF=' + After(Cell(438, false, 'pair')));
        Add(Answers, 'RAW_FIELD_FF_AGAIN=' + After(Cell(439, true, 'pair')));
        Add(Answers, 'RAW_FIELD_FF_FILT=' + After(Cell(440, true, 'pair')));
        Add(Answers, 'RAW_FIELD_IE=' + After(Cell(441, false, 'pair')));
        Add(Answers, 'RAW_FIELD_IE_AGAIN=' + After(Cell(442, true, 'pair')));
        Add(Answers, 'RAW_FIELD_IE_FILT=' + After(Cell(443, true, 'pair')));
        Add(Answers, 'RAW_FIELD_GT=' + After(Cell(444, false, 'pair')));
        Add(Answers, 'RAW_FIELD_GT_AGAIN=' + After(Cell(445, true, 'pair')));
        Add(Answers, 'RAW_FIELD_GT_FILT=' + After(Cell(446, true, 'pair')));
        Observer.Observe('TableRaw_FIELD', Answers);
        Observer.Expect('TableRaw_FIELD', 'RAW_FIELD_CN=ok RAW_FIELD_CN_AGAIN=ok RAW_FIELD_CN_FILT=ok RAW_FIELD_FF=ok RAW_FIELD_FF_AGAIN=ok RAW_FIELD_FF_FILT=ok RAW_FIELD_IE=ok RAW_FIELD_IE_AGAIN=ok RAW_FIELD_IE_FILT=ok RAW_FIELD_GT=ok RAW_FIELD_GT_AGAIN=ok RAW_FIELD_GT_FILT=ok');
        Observer.Verify();
    end;

    [Test]
    procedure Table_FIELD()
    var
        Answers: Text;
    begin
        Add(Answers, 'OWN_FIELD_CN=' + After(Cell(447, false, 'pair')));
        Add(Answers, 'OWN_FIELD_CN_AGAIN=' + After(Cell(448, true, 'pair')));
        Add(Answers, 'OWN_FIELD_CN_FILT=' + After(Cell(449, true, 'pair')));
        Add(Answers, 'OWN_FIELD_FF=' + After(Cell(450, false, 'pair')));
        Add(Answers, 'OWN_FIELD_FF_AGAIN=' + After(Cell(451, true, 'pair')));
        Add(Answers, 'OWN_FIELD_FF_FILT=' + After(Cell(452, true, 'pair')));
        Add(Answers, 'OWN_FIELD_IE=' + After(Cell(453, false, 'pair')));
        Add(Answers, 'OWN_FIELD_IE_AGAIN=' + After(Cell(454, true, 'pair')));
        Add(Answers, 'OWN_FIELD_IE_FILT=' + After(Cell(455, true, 'pair')));
        Add(Answers, 'OWN_FIELD_GT=' + After(Cell(456, false, 'pair')));
        Add(Answers, 'OWN_FIELD_GT_AGAIN=' + After(Cell(457, true, 'pair')));
        Add(Answers, 'OWN_FIELD_GT_FILT=' + After(Cell(458, true, 'pair')));
        Observer.Observe('Table_FIELD', Answers);
        Observer.Expect('Table_FIELD', 'OWN_FIELD_CN=ok OWN_FIELD_CN_AGAIN=ok OWN_FIELD_CN_FILT=ok OWN_FIELD_FF=ok OWN_FIELD_FF_AGAIN=ok OWN_FIELD_FF_FILT=ok OWN_FIELD_IE=ok OWN_FIELD_IE_AGAIN=ok OWN_FIELD_IE_FILT=ok OWN_FIELD_GT=ok OWN_FIELD_GT_AGAIN=ok OWN_FIELD_GT_FILT=ok');
        Observer.Verify();
    end;

    [Test]
    procedure TableRaw_ALLOBJ()
    var
        Answers: Text;
    begin
        Add(Answers, 'RAW_ALLOBJ_CN=' + After(Cell(459, false, 'pair')));
        Add(Answers, 'RAW_ALLOBJ_CN_AGAIN=' + After(Cell(460, true, 'pair')));
        Add(Answers, 'RAW_ALLOBJ_CN_FILT=' + After(Cell(461, true, 'pair')));
        Add(Answers, 'RAW_ALLOBJ_FF=' + After(Cell(462, false, 'pair')));
        Add(Answers, 'RAW_ALLOBJ_FF_AGAIN=' + After(Cell(463, true, 'pair')));
        Add(Answers, 'RAW_ALLOBJ_FF_FILT=' + After(Cell(464, true, 'pair')));
        Add(Answers, 'RAW_ALLOBJ_IE=' + After(Cell(465, false, 'pair')));
        Add(Answers, 'RAW_ALLOBJ_IE_AGAIN=' + After(Cell(466, true, 'pair')));
        Add(Answers, 'RAW_ALLOBJ_IE_FILT=' + After(Cell(467, true, 'pair')));
        Add(Answers, 'RAW_ALLOBJ_GT=' + After(Cell(468, false, 'pair')));
        Add(Answers, 'RAW_ALLOBJ_GT_AGAIN=' + After(Cell(469, true, 'pair')));
        Add(Answers, 'RAW_ALLOBJ_GT_FILT=' + After(Cell(470, true, 'pair')));
        Observer.Observe('TableRaw_ALLOBJ', Answers);
        Observer.Expect('TableRaw_ALLOBJ', 'RAW_ALLOBJ_CN=ok RAW_ALLOBJ_CN_AGAIN=ok RAW_ALLOBJ_CN_FILT=ok RAW_ALLOBJ_FF=ok RAW_ALLOBJ_FF_AGAIN=ok RAW_ALLOBJ_FF_FILT=ok RAW_ALLOBJ_IE=ok RAW_ALLOBJ_IE_AGAIN=ok RAW_ALLOBJ_IE_FILT=ok RAW_ALLOBJ_GT=ok RAW_ALLOBJ_GT_AGAIN=ok RAW_ALLOBJ_GT_FILT=ok');
        Observer.Verify();
    end;

    [Test]
    procedure Table_ALLOBJ()
    var
        Answers: Text;
    begin
        Add(Answers, 'OWN_ALLOBJ_CN=' + After(Cell(471, false, 'pair')));
        Add(Answers, 'OWN_ALLOBJ_CN_AGAIN=' + After(Cell(472, true, 'pair')));
        Add(Answers, 'OWN_ALLOBJ_CN_FILT=' + After(Cell(473, true, 'pair')));
        Add(Answers, 'OWN_ALLOBJ_FF=' + After(Cell(474, false, 'pair')));
        Add(Answers, 'OWN_ALLOBJ_FF_AGAIN=' + After(Cell(475, true, 'pair')));
        Add(Answers, 'OWN_ALLOBJ_FF_FILT=' + After(Cell(476, true, 'pair')));
        Add(Answers, 'OWN_ALLOBJ_IE=' + After(Cell(477, false, 'pair')));
        Add(Answers, 'OWN_ALLOBJ_IE_AGAIN=' + After(Cell(478, true, 'pair')));
        Add(Answers, 'OWN_ALLOBJ_IE_FILT=' + After(Cell(479, true, 'pair')));
        Add(Answers, 'OWN_ALLOBJ_GT=' + After(Cell(480, false, 'pair')));
        Add(Answers, 'OWN_ALLOBJ_GT_AGAIN=' + After(Cell(481, true, 'pair')));
        Add(Answers, 'OWN_ALLOBJ_GT_FILT=' + After(Cell(482, true, 'pair')));
        Observer.Observe('Table_ALLOBJ', Answers);
        Observer.Expect('Table_ALLOBJ', 'OWN_ALLOBJ_CN=ok OWN_ALLOBJ_CN_AGAIN=ok OWN_ALLOBJ_CN_FILT=ok OWN_ALLOBJ_FF=ok OWN_ALLOBJ_FF_AGAIN=ok OWN_ALLOBJ_FF_FILT=ok OWN_ALLOBJ_IE=ok OWN_ALLOBJ_IE_AGAIN=ok OWN_ALLOBJ_IE_FILT=ok OWN_ALLOBJ_GT=ok OWN_ALLOBJ_GT_AGAIN=ok OWN_ALLOBJ_GT_FILT=ok');
        Observer.Verify();
    end;

    [Test]
    procedure Table_COINFO()
    var
        Answers: Text;
    begin
        Add(Answers, 'OWN_COINFO_CN=' + After(Cell(495, false, 'pair')));
        Add(Answers, 'OWN_COINFO_CN_AGAIN=' + After(Cell(496, true, 'pair')));
        Add(Answers, 'OWN_COINFO_CN_FILT=' + After(Cell(497, true, 'pair')));
        Add(Answers, 'OWN_COINFO_FF=' + After(Cell(498, false, 'pair')));
        Add(Answers, 'OWN_COINFO_FF_AGAIN=' + After(Cell(499, true, 'pair')));
        Add(Answers, 'OWN_COINFO_FF_FILT=' + After(Cell(500, true, 'pair')));
        Add(Answers, 'OWN_COINFO_IE=' + After(Cell(501, false, 'pair')));
        Add(Answers, 'OWN_COINFO_IE_AGAIN=' + After(Cell(502, true, 'pair')));
        Add(Answers, 'OWN_COINFO_IE_FILT=' + After(Cell(503, true, 'pair')));
        Add(Answers, 'OWN_COINFO_GT=' + After(Cell(504, false, 'pair')));
        Add(Answers, 'OWN_COINFO_GT_AGAIN=' + After(Cell(505, true, 'pair')));
        Add(Answers, 'OWN_COINFO_GT_FILT=' + After(Cell(506, true, 'pair')));
        Observer.Observe('Table_COINFO', Answers);
        Observer.Expect('Table_COINFO', 'OWN_COINFO_CN=R OWN_COINFO_CN_AGAIN=ok OWN_COINFO_CN_FILT=R OWN_COINFO_FF=R OWN_COINFO_FF_AGAIN=ok OWN_COINFO_FF_FILT=R OWN_COINFO_IE=R OWN_COINFO_IE_AGAIN=ok OWN_COINFO_IE_FILT=R OWN_COINFO_GT=R OWN_COINFO_GT_AGAIN=ok OWN_COINFO_GT_FILT=ok');
        Observer.Verify();
    end;

    [Test]
    procedure Table_COMPANY()
    var
        Answers: Text;
    begin
        Add(Answers, 'OWN_COMPANY_CN=' + After(Cell(519, false, 'pair')));
        Add(Answers, 'OWN_COMPANY_CN_AGAIN=' + After(Cell(520, true, 'pair')));
        Add(Answers, 'OWN_COMPANY_CN_FILT=' + After(Cell(521, true, 'pair')));
        Add(Answers, 'OWN_COMPANY_FF=' + After(Cell(522, false, 'pair')));
        Add(Answers, 'OWN_COMPANY_FF_AGAIN=' + After(Cell(523, true, 'pair')));
        Add(Answers, 'OWN_COMPANY_FF_FILT=' + After(Cell(524, true, 'pair')));
        Add(Answers, 'OWN_COMPANY_IE=' + After(Cell(525, false, 'pair')));
        Add(Answers, 'OWN_COMPANY_IE_AGAIN=' + After(Cell(526, true, 'pair')));
        Add(Answers, 'OWN_COMPANY_IE_FILT=' + After(Cell(527, true, 'pair')));
        Add(Answers, 'OWN_COMPANY_GT=' + After(Cell(528, false, 'pair')));
        Add(Answers, 'OWN_COMPANY_GT_AGAIN=' + After(Cell(529, true, 'pair')));
        Add(Answers, 'OWN_COMPANY_GT_FILT=' + After(Cell(530, true, 'pair')));
        Observer.Observe('Table_COMPANY', Answers);
        Observer.Expect('Table_COMPANY', 'OWN_COMPANY_CN=R OWN_COMPANY_CN_AGAIN=ok OWN_COMPANY_CN_FILT=R OWN_COMPANY_FF=R OWN_COMPANY_FF_AGAIN=ok OWN_COMPANY_FF_FILT=R OWN_COMPANY_IE=R OWN_COMPANY_IE_AGAIN=ok OWN_COMPANY_IE_FILT=R OWN_COMPANY_GT=R OWN_COMPANY_GT_AGAIN=ok OWN_COMPANY_GT_FILT=ok');
        Observer.Verify();
    end;

    [Test]
    procedure Table_USER()
    var
        Answers: Text;
    begin
        Add(Answers, 'OWN_USER_CN=' + After(Cell(543, false, 'pair')));
        Add(Answers, 'OWN_USER_CN_AGAIN=' + After(Cell(544, true, 'pair')));
        Add(Answers, 'OWN_USER_CN_FILT=' + After(Cell(545, true, 'pair')));
        Add(Answers, 'OWN_USER_FF=' + After(Cell(546, false, 'pair')));
        Add(Answers, 'OWN_USER_FF_AGAIN=' + After(Cell(547, true, 'pair')));
        Add(Answers, 'OWN_USER_FF_FILT=' + After(Cell(548, true, 'pair')));
        Add(Answers, 'OWN_USER_IE=' + After(Cell(549, false, 'pair')));
        Add(Answers, 'OWN_USER_IE_AGAIN=' + After(Cell(550, true, 'pair')));
        Add(Answers, 'OWN_USER_IE_FILT=' + After(Cell(551, true, 'pair')));
        Add(Answers, 'OWN_USER_GT=' + After(Cell(552, false, 'pair')));
        Add(Answers, 'OWN_USER_GT_AGAIN=' + After(Cell(553, true, 'pair')));
        Add(Answers, 'OWN_USER_GT_FILT=' + After(Cell(554, true, 'pair')));
        Observer.Observe('Table_USER', Answers);
        Observer.Expect('Table_USER', 'OWN_USER_CN=R OWN_USER_CN_AGAIN=ok OWN_USER_CN_FILT=R OWN_USER_FF=R OWN_USER_FF_AGAIN=ok OWN_USER_FF_FILT=R OWN_USER_IE=R OWN_USER_IE_AGAIN=ok OWN_USER_IE_FILT=R OWN_USER_GT=R OWN_USER_GT_AGAIN=ok OWN_USER_GT_FILT=ok');
        Observer.Verify();
    end;

    [Test]
    procedure TableRaw_SESSION()
    var
        Answers: Text;
    begin
        Add(Answers, 'RAW_SESSION_CN=' + After(Cell(555, false, 'pair')));
        Add(Answers, 'RAW_SESSION_CN_AGAIN=' + After(Cell(556, true, 'pair')));
        Add(Answers, 'RAW_SESSION_CN_FILT=' + After(Cell(557, true, 'pair')));
        Add(Answers, 'RAW_SESSION_FF=' + After(Cell(558, false, 'pair')));
        Add(Answers, 'RAW_SESSION_FF_AGAIN=' + After(Cell(559, true, 'pair')));
        Add(Answers, 'RAW_SESSION_FF_FILT=' + After(Cell(560, true, 'pair')));
        Add(Answers, 'RAW_SESSION_IE=' + After(Cell(561, false, 'pair')));
        Add(Answers, 'RAW_SESSION_IE_AGAIN=' + After(Cell(562, true, 'pair')));
        Add(Answers, 'RAW_SESSION_IE_FILT=' + After(Cell(563, true, 'pair')));
        Add(Answers, 'RAW_SESSION_GT=' + After(Cell(564, false, 'pair')));
        Add(Answers, 'RAW_SESSION_GT_AGAIN=' + After(Cell(565, true, 'pair')));
        Add(Answers, 'RAW_SESSION_GT_FILT=' + After(Cell(566, true, 'pair')));
        Observer.Observe('TableRaw_SESSION', Answers);
        Observer.Expect('TableRaw_SESSION', 'RAW_SESSION_CN=R RAW_SESSION_CN_AGAIN=R RAW_SESSION_CN_FILT=R RAW_SESSION_FF=R RAW_SESSION_FF_AGAIN=R RAW_SESSION_FF_FILT=R RAW_SESSION_IE=R RAW_SESSION_IE_AGAIN=R RAW_SESSION_IE_FILT=R RAW_SESSION_GT=R RAW_SESSION_GT_AGAIN=R RAW_SESSION_GT_FILT=R');
        Observer.Verify();
    end;

    [Test]
    procedure Table_SESSION()
    var
        Answers: Text;
    begin
        Add(Answers, 'OWN_SESSION_CN=' + After(Cell(567, false, 'pair')));
        Add(Answers, 'OWN_SESSION_CN_AGAIN=' + After(Cell(568, true, 'pair')));
        Add(Answers, 'OWN_SESSION_CN_FILT=' + After(Cell(569, true, 'pair')));
        Add(Answers, 'OWN_SESSION_FF=' + After(Cell(570, false, 'pair')));
        Add(Answers, 'OWN_SESSION_FF_AGAIN=' + After(Cell(571, true, 'pair')));
        Add(Answers, 'OWN_SESSION_FF_FILT=' + After(Cell(572, true, 'pair')));
        Add(Answers, 'OWN_SESSION_IE=' + After(Cell(573, false, 'pair')));
        Add(Answers, 'OWN_SESSION_IE_AGAIN=' + After(Cell(574, true, 'pair')));
        Add(Answers, 'OWN_SESSION_IE_FILT=' + After(Cell(575, true, 'pair')));
        Add(Answers, 'OWN_SESSION_GT=' + After(Cell(576, false, 'pair')));
        Add(Answers, 'OWN_SESSION_GT_AGAIN=' + After(Cell(577, true, 'pair')));
        Add(Answers, 'OWN_SESSION_GT_FILT=' + After(Cell(578, true, 'pair')));
        Observer.Observe('Table_SESSION', Answers);
        Observer.Expect('Table_SESSION', 'OWN_SESSION_CN=R OWN_SESSION_CN_AGAIN=R OWN_SESSION_CN_FILT=R OWN_SESSION_FF=R OWN_SESSION_FF_AGAIN=R OWN_SESSION_FF_FILT=R OWN_SESSION_IE=R OWN_SESSION_IE_AGAIN=R OWN_SESSION_IE_FILT=R OWN_SESSION_GT=R OWN_SESSION_GT_AGAIN=R OWN_SESSION_GT_FILT=R');
        Observer.Verify();
    end;

    [Test]
    procedure Table_MEDIA()
    var
        Answers: Text;
    begin
        Add(Answers, 'OWN_MEDIA_CN=' + After(Cell(591, false, 'pair')));
        Add(Answers, 'OWN_MEDIA_CN_AGAIN=' + After(Cell(592, true, 'pair')));
        Add(Answers, 'OWN_MEDIA_CN_FILT=' + After(Cell(593, true, 'pair')));
        Add(Answers, 'OWN_MEDIA_FF=' + After(Cell(594, false, 'pair')));
        Add(Answers, 'OWN_MEDIA_FF_AGAIN=' + After(Cell(595, true, 'pair')));
        Add(Answers, 'OWN_MEDIA_FF_FILT=' + After(Cell(596, true, 'pair')));
        Add(Answers, 'OWN_MEDIA_IE=' + After(Cell(597, false, 'pair')));
        Add(Answers, 'OWN_MEDIA_IE_AGAIN=' + After(Cell(598, true, 'pair')));
        Add(Answers, 'OWN_MEDIA_IE_FILT=' + After(Cell(599, true, 'pair')));
        Add(Answers, 'OWN_MEDIA_GT=' + After(Cell(600, false, 'pair')));
        Add(Answers, 'OWN_MEDIA_GT_AGAIN=' + After(Cell(601, true, 'pair')));
        Add(Answers, 'OWN_MEDIA_GT_FILT=' + After(Cell(602, true, 'pair')));
        Observer.Observe('Table_MEDIA', Answers);
        Observer.Expect('Table_MEDIA', 'OWN_MEDIA_CN=R OWN_MEDIA_CN_AGAIN=ok OWN_MEDIA_CN_FILT=R OWN_MEDIA_FF=R OWN_MEDIA_FF_AGAIN=ok OWN_MEDIA_FF_FILT=R OWN_MEDIA_IE=R OWN_MEDIA_IE_AGAIN=ok OWN_MEDIA_IE_FILT=R OWN_MEDIA_GT=R OWN_MEDIA_GT_AGAIN=ok OWN_MEDIA_GT_FILT=ok');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetToEnd_50Rows()
    var
        Answers: Text;
    begin
        Add(Answers, 'END50_CN=' + Cell(603, true, 'pair'));
        Add(Answers, 'END50_FF=' + Cell(604, true, 'pair'));
        Add(Answers, 'END50_FD=' + Cell(605, true, 'pair'));
        Add(Answers, 'END50_FS=' + Cell(606, true, 'pair'));
        Add(Answers, 'END50_IE=' + Cell(607, true, 'pair'));
        Observer.Observe('FindSetToEnd_50Rows', Answers);
        Observer.Expect('FindSetToEnd_50Rows', 'END50_CN=50:ok END50_FF=true:ok END50_FD=true:ok END50_FS=true:ok END50_IE=false:ok');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetToEnd_100Rows()
    var
        Answers: Text;
    begin
        Add(Answers, 'END100_CN=' + Cell(608, true, 'pair'));
        Add(Answers, 'END100_FF=' + Cell(609, true, 'pair'));
        Add(Answers, 'END100_FD=' + Cell(610, true, 'pair'));
        Add(Answers, 'END100_FS=' + Cell(611, true, 'pair'));
        Add(Answers, 'END100_IE=' + Cell(612, true, 'pair'));
        Observer.Observe('FindSetToEnd_100Rows', Answers);
        Observer.Expect('FindSetToEnd_100Rows', 'END100_CN=100:ok END100_FF=true:ok END100_FD=true:ok END100_FS=true:ok END100_IE=false:ok');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetToEnd_1000Rows()
    var
        Answers: Text;
    begin
        Add(Answers, 'END1000_CN=' + Cell(804, true, 'pair'));
        Add(Answers, 'END1000_FF=' + Cell(805, true, 'pair'));
        Add(Answers, 'END1000_FD=' + Cell(806, true, 'pair'));
        Add(Answers, 'END1000_FS=' + Cell(807, true, 'pair'));
        Add(Answers, 'END1000_IE=' + Cell(808, true, 'pair'));
        Observer.Observe('FindSetToEnd_1000Rows', Answers);
        Observer.Expect('FindSetToEnd_1000Rows', 'END1000_CN=1000:ok END1000_FF=true:ok END1000_FD=true:ok END1000_FS=true:ok END1000_IE=false:ok');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetToEnd_5000Rows()
    var
        Answers: Text;
    begin
        Add(Answers, 'END5000_CN=' + Cell(809, true, 'pair'));
        Add(Answers, 'END5000_FF=' + Cell(810, true, 'pair'));
        Add(Answers, 'END5000_FD=' + Cell(811, true, 'pair'));
        Add(Answers, 'END5000_FS=' + Cell(812, true, 'pair'));
        Add(Answers, 'END5000_IE=' + Cell(813, true, 'pair'));
        Observer.Observe('FindSetToEnd_5000Rows', Answers);
        Observer.Expect('FindSetToEnd_5000Rows', 'END5000_CN=5000:ok END5000_FF=true:R END5000_FD=true:R END5000_FS=true:R END5000_IE=false:ok');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetHalf_1000Rows()
    var
        Answers: Text;
    begin
        Add(Answers, 'HALF1000_CN=' + Cell(814, true, 'pair'));
        Add(Answers, 'HALF1000_FF=' + Cell(815, true, 'pair'));
        Add(Answers, 'HALF1000_FD=' + Cell(816, true, 'pair'));
        Add(Answers, 'HALF1000_FS=' + Cell(817, true, 'pair'));
        Add(Answers, 'HALF1000_IE=' + Cell(818, true, 'pair'));
        Observer.Observe('FindSetHalf_1000Rows', Answers);
        Observer.Expect('FindSetHalf_1000Rows', 'HALF1000_CN=1000:R HALF1000_FF=true:R HALF1000_FD=true:R HALF1000_FS=true:R HALF1000_IE=false:ok');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_AfterCN_1()
    var
        Answers: Text;
    begin
        Add(Answers, 'CN_FF_KEEP=' + Cell(628, true, 'pair'));
        Add(Answers, 'CN_FF_MARK=' + Cell(629, true, 'pair'));
        Add(Answers, 'CN_FF_RU=' + Cell(630, true, 'pair'));
        Add(Answers, 'CN_FF_UPDL=' + Cell(631, true, 'pair'));
        Add(Answers, 'CN_FF_KEY2=' + Cell(632, true, 'pair'));
        Add(Answers, 'CN_FL_KEEP=' + Cell(633, true, 'pair'));
        Add(Answers, 'CN_FL_MARK=' + Cell(634, true, 'pair'));
        Add(Answers, 'CN_FL_RU=' + Cell(635, true, 'pair'));
        Add(Answers, 'CN_FL_UPDL=' + Cell(636, true, 'pair'));
        Add(Answers, 'CN_FL_KEY2=' + Cell(637, true, 'pair'));
        Add(Answers, 'CN_IE_KEEP=' + Cell(638, true, 'pair'));
        Add(Answers, 'CN_IE_MARK=' + Cell(639, true, 'pair'));
        Add(Answers, 'CN_IE_RU=' + Cell(640, true, 'pair'));
        Observer.Observe('Mixed_AfterCN_1', Answers);
        Observer.Expect('Mixed_AfterCN_1', 'CN_FF_KEEP=true:R CN_FF_MARK=true:R CN_FF_RU=true:R CN_FF_UPDL=true:R CN_FF_KEY2=true:R CN_FL_KEEP=true:R CN_FL_MARK=true:R CN_FL_RU=true:R CN_FL_UPDL=true:R CN_FL_KEY2=true:R CN_IE_KEEP=false:R CN_IE_MARK=false:R CN_IE_RU=false:R');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_AfterCN_2()
    var
        Answers: Text;
    begin
        Add(Answers, 'CN_IE_UPDL=' + Cell(641, true, 'pair'));
        Add(Answers, 'CN_IE_KEY2=' + Cell(642, true, 'pair'));
        Add(Answers, 'CN_GT_KEEP=' + Cell(643, true, 'pair'));
        Add(Answers, 'CN_GT_MARK=' + Cell(644, true, 'pair'));
        Add(Answers, 'CN_GT_RU=' + Cell(645, true, 'pair'));
        Add(Answers, 'CN_GT_UPDL=' + Cell(646, true, 'pair'));
        Add(Answers, 'CN_GT_KEY2=' + Cell(647, true, 'pair'));
        Observer.Observe('Mixed_AfterCN_2', Answers);
        Observer.Expect('Mixed_AfterCN_2', 'CN_IE_UPDL=false:R CN_IE_KEY2=false:ok CN_GT_KEEP=true:R CN_GT_MARK=true:R CN_GT_RU=true:R CN_GT_UPDL=true:R CN_GT_KEY2=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_AfterFF_1()
    var
        Answers: Text;
    begin
        Add(Answers, 'FF_CN_KEEP=' + Cell(648, true, 'pair'));
        Add(Answers, 'FF_CN_MARK=' + Cell(649, true, 'pair'));
        Add(Answers, 'FF_CN_RU=' + Cell(650, true, 'pair'));
        Add(Answers, 'FF_CN_UPDL=' + Cell(651, true, 'pair'));
        Add(Answers, 'FF_CN_KEY2=' + Cell(652, true, 'pair'));
        Add(Answers, 'FF_FL_KEEP=' + Cell(653, true, 'pair'));
        Add(Answers, 'FF_FL_MARK=' + Cell(654, true, 'pair'));
        Add(Answers, 'FF_FL_RU=' + Cell(655, true, 'pair'));
        Add(Answers, 'FF_FL_UPDL=' + Cell(656, true, 'pair'));
        Add(Answers, 'FF_FL_KEY2=' + Cell(657, true, 'pair'));
        Add(Answers, 'FF_IE_KEEP=' + Cell(658, true, 'pair'));
        Add(Answers, 'FF_IE_MARK=' + Cell(659, true, 'pair'));
        Add(Answers, 'FF_IE_RU=' + Cell(660, true, 'pair'));
        Observer.Observe('Mixed_AfterFF_1', Answers);
        Observer.Expect('Mixed_AfterFF_1', 'FF_CN_KEEP=1:R FF_CN_MARK=1:R FF_CN_RU=1:R FF_CN_UPDL=1:R FF_CN_KEY2=1:R FF_FL_KEEP=true:R FF_FL_MARK=true:R FF_FL_RU=true:R FF_FL_UPDL=true:R FF_FL_KEY2=true:R FF_IE_KEEP=false:R FF_IE_MARK=false:R FF_IE_RU=false:R');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_AfterFF_2()
    var
        Answers: Text;
    begin
        Add(Answers, 'FF_IE_UPDL=' + Cell(661, true, 'pair'));
        Add(Answers, 'FF_IE_KEY2=' + Cell(662, true, 'pair'));
        Add(Answers, 'FF_GT_KEEP=' + Cell(663, true, 'pair'));
        Add(Answers, 'FF_GT_MARK=' + Cell(664, true, 'pair'));
        Add(Answers, 'FF_GT_RU=' + Cell(665, true, 'pair'));
        Add(Answers, 'FF_GT_UPDL=' + Cell(666, true, 'pair'));
        Add(Answers, 'FF_GT_KEY2=' + Cell(667, true, 'pair'));
        Observer.Observe('Mixed_AfterFF_2', Answers);
        Observer.Expect('Mixed_AfterFF_2', 'FF_IE_UPDL=false:R FF_IE_KEY2=false:ok FF_GT_KEEP=true:R FF_GT_MARK=true:R FF_GT_RU=true:R FF_GT_UPDL=true:R FF_GT_KEY2=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_AfterFL_1()
    var
        Answers: Text;
    begin
        Add(Answers, 'FL_CN_KEEP=' + Cell(668, true, 'pair'));
        Add(Answers, 'FL_CN_MARK=' + Cell(669, true, 'pair'));
        Add(Answers, 'FL_CN_RU=' + Cell(670, true, 'pair'));
        Add(Answers, 'FL_CN_UPDL=' + Cell(671, true, 'pair'));
        Add(Answers, 'FL_CN_KEY2=' + Cell(672, true, 'pair'));
        Add(Answers, 'FL_FF_KEEP=' + Cell(673, true, 'pair'));
        Add(Answers, 'FL_FF_MARK=' + Cell(674, true, 'pair'));
        Add(Answers, 'FL_FF_RU=' + Cell(675, true, 'pair'));
        Add(Answers, 'FL_FF_UPDL=' + Cell(676, true, 'pair'));
        Add(Answers, 'FL_FF_KEY2=' + Cell(677, true, 'pair'));
        Add(Answers, 'FL_IE_KEEP=' + Cell(678, true, 'pair'));
        Add(Answers, 'FL_IE_MARK=' + Cell(679, true, 'pair'));
        Add(Answers, 'FL_IE_RU=' + Cell(680, true, 'pair'));
        Observer.Observe('Mixed_AfterFL_1', Answers);
        Observer.Expect('Mixed_AfterFL_1', 'FL_CN_KEEP=1:R FL_CN_MARK=1:R FL_CN_RU=1:R FL_CN_UPDL=1:R FL_CN_KEY2=1:R FL_FF_KEEP=true:R FL_FF_MARK=true:R FL_FF_RU=true:R FL_FF_UPDL=true:R FL_FF_KEY2=true:R FL_IE_KEEP=false:R FL_IE_MARK=false:R FL_IE_RU=false:R');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_AfterFL_2()
    var
        Answers: Text;
    begin
        Add(Answers, 'FL_IE_UPDL=' + Cell(681, true, 'pair'));
        Add(Answers, 'FL_IE_KEY2=' + Cell(682, true, 'pair'));
        Add(Answers, 'FL_GT_KEEP=' + Cell(683, true, 'pair'));
        Add(Answers, 'FL_GT_MARK=' + Cell(684, true, 'pair'));
        Add(Answers, 'FL_GT_RU=' + Cell(685, true, 'pair'));
        Add(Answers, 'FL_GT_UPDL=' + Cell(686, true, 'pair'));
        Add(Answers, 'FL_GT_KEY2=' + Cell(687, true, 'pair'));
        Observer.Observe('Mixed_AfterFL_2', Answers);
        Observer.Expect('Mixed_AfterFL_2', 'FL_IE_UPDL=false:R FL_IE_KEY2=false:ok FL_GT_KEEP=true:R FL_GT_MARK=true:R FL_GT_RU=true:R FL_GT_UPDL=true:R FL_GT_KEY2=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_AfterGT_1()
    var
        Answers: Text;
    begin
        Add(Answers, 'GT_CN_KEEP=' + Cell(688, true, 'pair'));
        Add(Answers, 'GT_CN_MARK=' + Cell(689, true, 'pair'));
        Add(Answers, 'GT_CN_RU=' + Cell(690, true, 'pair'));
        Add(Answers, 'GT_CN_UPDL=' + Cell(691, true, 'pair'));
        Add(Answers, 'GT_CN_KEY2=' + Cell(692, true, 'pair'));
        Add(Answers, 'GT_FF_KEEP=' + Cell(693, true, 'pair'));
        Add(Answers, 'GT_FF_MARK=' + Cell(694, true, 'pair'));
        Add(Answers, 'GT_FF_RU=' + Cell(695, true, 'pair'));
        Add(Answers, 'GT_FF_UPDL=' + Cell(696, true, 'pair'));
        Add(Answers, 'GT_FF_KEY2=' + Cell(697, true, 'pair'));
        Add(Answers, 'GT_FL_KEEP=' + Cell(698, true, 'pair'));
        Add(Answers, 'GT_FL_MARK=' + Cell(699, true, 'pair'));
        Add(Answers, 'GT_FL_RU=' + Cell(700, true, 'pair'));
        Observer.Observe('Mixed_AfterGT_1', Answers);
        Observer.Expect('Mixed_AfterGT_1', 'GT_CN_KEEP=1:R GT_CN_MARK=1:R GT_CN_RU=1:R GT_CN_UPDL=1:R GT_CN_KEY2=1:R GT_FF_KEEP=true:ok GT_FF_MARK=true:R GT_FF_RU=true:R GT_FF_UPDL=true:R GT_FF_KEY2=true:R GT_FL_KEEP=true:ok GT_FL_MARK=true:R GT_FL_RU=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_AfterGT_2()
    var
        Answers: Text;
    begin
        Add(Answers, 'GT_FL_UPDL=' + Cell(701, true, 'pair'));
        Add(Answers, 'GT_FL_KEY2=' + Cell(702, true, 'pair'));
        Add(Answers, 'GT_IE_KEEP=' + Cell(703, true, 'pair'));
        Add(Answers, 'GT_IE_MARK=' + Cell(704, true, 'pair'));
        Add(Answers, 'GT_IE_RU=' + Cell(705, true, 'pair'));
        Add(Answers, 'GT_IE_UPDL=' + Cell(706, true, 'pair'));
        Add(Answers, 'GT_IE_KEY2=' + Cell(707, true, 'pair'));
        Add(Answers, 'GT_GT_KEEP=' + Cell(708, true, 'pair'));
        Add(Answers, 'GT_GT_MARK=' + Cell(709, true, 'pair'));
        Add(Answers, 'GT_GT_RU=' + Cell(710, true, 'pair'));
        Add(Answers, 'GT_GT_UPDL=' + Cell(711, true, 'pair'));
        Add(Answers, 'GT_GT_KEY2=' + Cell(712, true, 'pair'));
        Observer.Observe('Mixed_AfterGT_2', Answers);
        Observer.Expect('Mixed_AfterGT_2', 'GT_FL_UPDL=true:R GT_FL_KEY2=true:R GT_IE_KEEP=false:R GT_IE_MARK=false:R GT_IE_RU=false:R GT_IE_UPDL=false:R GT_IE_KEY2=false:R GT_GT_KEEP=true:ok GT_GT_MARK=true:ok GT_GT_RU=true:ok GT_GT_UPDL=true:R GT_GT_KEY2=true:ok');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_AfterFN_1()
    var
        Answers: Text;
    begin
        Add(Answers, 'FN_CN_KEEP=' + Cell(713, true, 'pair'));
        Add(Answers, 'FN_CN_MARK=' + Cell(714, true, 'pair'));
        Add(Answers, 'FN_CN_RU=' + Cell(715, true, 'pair'));
        Add(Answers, 'FN_CN_UPDL=' + Cell(716, true, 'pair'));
        Add(Answers, 'FN_CN_KEY2=' + Cell(717, true, 'pair'));
        Add(Answers, 'FN_FF_KEEP=' + Cell(718, true, 'pair'));
        Add(Answers, 'FN_FF_MARK=' + Cell(719, true, 'pair'));
        Add(Answers, 'FN_FF_RU=' + Cell(720, true, 'pair'));
        Add(Answers, 'FN_FF_UPDL=' + Cell(721, true, 'pair'));
        Add(Answers, 'FN_FF_KEY2=' + Cell(722, true, 'pair'));
        Add(Answers, 'FN_FL_KEEP=' + Cell(723, true, 'pair'));
        Add(Answers, 'FN_FL_MARK=' + Cell(724, true, 'pair'));
        Add(Answers, 'FN_FL_RU=' + Cell(725, true, 'pair'));
        Observer.Observe('Mixed_AfterFN_1', Answers);
        Observer.Expect('Mixed_AfterFN_1', 'FN_CN_KEEP=1:R FN_CN_MARK=1:R FN_CN_RU=1:R FN_CN_UPDL=1:R FN_CN_KEY2=1:ok FN_FF_KEEP=true:R FN_FF_MARK=true:R FN_FF_RU=true:R FN_FF_UPDL=true:R FN_FF_KEY2=true:R FN_FL_KEEP=true:R FN_FL_MARK=true:R FN_FL_RU=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_AfterFN_2()
    var
        Answers: Text;
    begin
        Add(Answers, 'FN_FL_UPDL=' + Cell(726, true, 'pair'));
        Add(Answers, 'FN_FL_KEY2=' + Cell(727, true, 'pair'));
        Add(Answers, 'FN_IE_KEEP=' + Cell(728, true, 'pair'));
        Add(Answers, 'FN_IE_MARK=' + Cell(729, true, 'pair'));
        Add(Answers, 'FN_IE_RU=' + Cell(730, true, 'pair'));
        Add(Answers, 'FN_IE_UPDL=' + Cell(731, true, 'pair'));
        Add(Answers, 'FN_IE_KEY2=' + Cell(732, true, 'pair'));
        Add(Answers, 'FN_GT_KEEP=' + Cell(733, true, 'pair'));
        Add(Answers, 'FN_GT_MARK=' + Cell(734, true, 'pair'));
        Add(Answers, 'FN_GT_RU=' + Cell(735, true, 'pair'));
        Add(Answers, 'FN_GT_UPDL=' + Cell(736, true, 'pair'));
        Add(Answers, 'FN_GT_KEY2=' + Cell(737, true, 'pair'));
        Observer.Observe('Mixed_AfterFN_2', Answers);
        Observer.Expect('Mixed_AfterFN_2', 'FN_FL_UPDL=true:R FN_FL_KEY2=true:R FN_IE_KEEP=false:R FN_IE_MARK=false:R FN_IE_RU=false:R FN_IE_UPDL=false:R FN_IE_KEY2=false:ok FN_GT_KEEP=true:R FN_GT_MARK=true:R FN_GT_RU=true:R FN_GT_UPDL=true:R FN_GT_KEY2=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure AfterInit_SAMEEVENT()
    var
        Answers: Text;
    begin
        Add(Answers, 'SAMEEVENT_NONE=' + Cell(738, false, 'init'));
        Add(Answers, 'SAMEEVENT_CN=' + Cell(739, false, 'init'));
        Add(Answers, 'SAMEEVENT_CN_AGAIN=' + Cell(740, true, 'init'));
        Add(Answers, 'SAMEEVENT_CN_TWICE=' + Cell(741, false, 'init'));
        Add(Answers, 'SAMEEVENT_FF=' + Cell(742, false, 'init'));
        Add(Answers, 'SAMEEVENT_FF_AGAIN=' + Cell(743, true, 'init'));
        Add(Answers, 'SAMEEVENT_FF_TWICE=' + Cell(744, false, 'init'));
        Add(Answers, 'SAMEEVENT_FS=' + Cell(745, false, 'init'));
        Add(Answers, 'SAMEEVENT_FS_AGAIN=' + Cell(746, true, 'init'));
        Add(Answers, 'SAMEEVENT_FS_TWICE=' + Cell(747, false, 'init'));
        Add(Answers, 'SAMEEVENT_FN=' + Cell(748, false, 'init'));
        Add(Answers, 'SAMEEVENT_FN_AGAIN=' + Cell(749, true, 'init'));
        Add(Answers, 'SAMEEVENT_FN_TWICE=' + Cell(750, false, 'init'));
        Observer.Observe('AfterInit_SAMEEVENT', Answers);
        Observer.Expect('AfterInit_SAMEEVENT', 'SAMEEVENT_NONE=none:ok SAMEEVENT_CN=1:R SAMEEVENT_CN_AGAIN=1:ok SAMEEVENT_CN_TWICE=1:R SAMEEVENT_FF=true:R SAMEEVENT_FF_AGAIN=true:ok SAMEEVENT_FF_TWICE=true:R SAMEEVENT_FS=true:R SAMEEVENT_FS_AGAIN=true:R SAMEEVENT_FS_TWICE=true:R SAMEEVENT_FN=true:R SAMEEVENT_FN_AGAIN=true:ok SAMEEVENT_FN_TWICE=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure AfterInit_COMPANYOPEN()
    var
        Answers: Text;
    begin
        Add(Answers, 'COMPANYOPEN_NONE=' + Cell(751, false, 'initopen'));
        Add(Answers, 'COMPANYOPEN_CN=' + Cell(752, false, 'initopen'));
        Add(Answers, 'COMPANYOPEN_CN_AGAIN=' + Cell(753, true, 'initopen'));
        Add(Answers, 'COMPANYOPEN_CN_TWICE=' + Cell(754, false, 'initopen'));
        Add(Answers, 'COMPANYOPEN_FF=' + Cell(755, false, 'initopen'));
        Add(Answers, 'COMPANYOPEN_FF_AGAIN=' + Cell(756, true, 'initopen'));
        Add(Answers, 'COMPANYOPEN_FF_TWICE=' + Cell(757, false, 'initopen'));
        Add(Answers, 'COMPANYOPEN_FS=' + Cell(758, false, 'initopen'));
        Add(Answers, 'COMPANYOPEN_FS_AGAIN=' + Cell(759, true, 'initopen'));
        Add(Answers, 'COMPANYOPEN_FS_TWICE=' + Cell(760, false, 'initopen'));
        Add(Answers, 'COMPANYOPEN_FN=' + Cell(761, false, 'initopen'));
        Add(Answers, 'COMPANYOPEN_FN_AGAIN=' + Cell(762, true, 'initopen'));
        Add(Answers, 'COMPANYOPEN_FN_TWICE=' + Cell(763, false, 'initopen'));
        Observer.Observe('AfterInit_COMPANYOPEN', Answers);
        Observer.Expect('AfterInit_COMPANYOPEN', 'COMPANYOPEN_NONE=none:ok COMPANYOPEN_CN=1:R COMPANYOPEN_CN_AGAIN=1:ok COMPANYOPEN_CN_TWICE=1:R COMPANYOPEN_FF=true:R COMPANYOPEN_FF_AGAIN=true:ok COMPANYOPEN_FF_TWICE=true:R COMPANYOPEN_FS=true:R COMPANYOPEN_FS_AGAIN=true:R COMPANYOPEN_FS_TWICE=true:R COMPANYOPEN_FN=true:R COMPANYOPEN_FN_AGAIN=true:ok COMPANYOPEN_FN_TWICE=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure Raise_OPEN_FUNC()
    var
        Answers: Text;
    begin
        Add(Answers, 'OPEN_FUNC_NONE=' + Cell(764, false, 'fn'));
        Add(Answers, 'OPEN_FUNC_CN=' + Cell(765, false, 'fn'));
        Observer.Observe('Raise_OPEN_FUNC', Answers);
        Observer.Expect('Raise_OPEN_FUNC', 'OPEN_FUNC_NONE=ran OPEN_FUNC_CN=StartSession false ');
        Observer.Verify();
    end;

    [Test]
    procedure Raise_OPEN_STMT()
    var
        Answers: Text;
    begin
        Add(Answers, 'OPEN_STMT_NONE=' + Cell(766, false, 'st'));
        Add(Answers, 'OPEN_STMT_CN=' + Cell(767, false, 'st'));
        Observer.Observe('Raise_OPEN_STMT', Answers);
        Observer.Expect('Raise_OPEN_STMT', 'OPEN_STMT_NONE=statement ok OPEN_STMT_CN=statement raised: the following error occurred: ''The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.''\\');
        Observer.Verify();
    end;

    [Test]
    procedure Raise_INIT_FUNC()
    var
        Answers: Text;
    begin
        Add(Answers, 'INIT_FUNC_NONE=' + Cell(768, false, 'initfn'));
        Add(Answers, 'INIT_FUNC_CN=' + Cell(769, false, 'initfn'));
        Observer.Observe('Raise_INIT_FUNC', Answers);
        Observer.Expect('Raise_INIT_FUNC', 'INIT_FUNC_NONE=ran INIT_FUNC_CN=StartSession false ');
        Observer.Verify();
    end;

    [Test]
    procedure Raise_INIT_STMT()
    var
        Answers: Text;
    begin
        Add(Answers, 'INIT_STMT_NONE=' + Cell(770, false, 'initst'));
        Add(Answers, 'INIT_STMT_CN=' + Cell(771, false, 'initst'));
        Observer.Observe('Raise_INIT_STMT', Answers);
        Observer.Expect('Raise_INIT_STMT', 'INIT_STMT_NONE=statement ok INIT_STMT_CN=statement raised: the following error occurred: ''The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from UpdateNoLocks to Update.''\\');
        Observer.Verify();
    end;

    [Test]
    procedure Virtual_INT()
    var
        Answers: Text;
    begin
        Add(Answers, 'VT_INT_FS=' + After(Cell(772, false, 'pair')));
        Add(Answers, 'VT_INT_FS_AGAIN=' + After(Cell(773, true, 'pair')));
        Add(Answers, 'VT_INT_FN=' + After(Cell(774, false, 'pair')));
        Add(Answers, 'VT_INT_FN_AGAIN=' + After(Cell(775, true, 'pair')));
        Add(Answers, 'VT_INT_FD=' + After(Cell(776, false, 'pair')));
        Add(Answers, 'VT_INT_FD_AGAIN=' + After(Cell(777, true, 'pair')));
        Add(Answers, 'VT_INT_FL=' + After(Cell(778, false, 'pair')));
        Add(Answers, 'VT_INT_FL_AGAIN=' + After(Cell(779, true, 'pair')));
        Observer.Observe('Virtual_INT', Answers);
        Observer.Expect('Virtual_INT', 'VT_INT_FS=ok VT_INT_FS_AGAIN=ok VT_INT_FN=ok VT_INT_FN_AGAIN=ok VT_INT_FD=ok VT_INT_FD_AGAIN=ok VT_INT_FL=ok VT_INT_FL_AGAIN=ok');
        Observer.Verify();
    end;

    [Test]
    procedure Virtual_DATE()
    var
        Answers: Text;
    begin
        Add(Answers, 'VT_DATE_FS=' + After(Cell(780, false, 'pair')));
        Add(Answers, 'VT_DATE_FS_AGAIN=' + After(Cell(781, true, 'pair')));
        Add(Answers, 'VT_DATE_FN=' + After(Cell(782, false, 'pair')));
        Add(Answers, 'VT_DATE_FN_AGAIN=' + After(Cell(783, true, 'pair')));
        Add(Answers, 'VT_DATE_FD=' + After(Cell(784, false, 'pair')));
        Add(Answers, 'VT_DATE_FD_AGAIN=' + After(Cell(785, true, 'pair')));
        Add(Answers, 'VT_DATE_FL=' + After(Cell(786, false, 'pair')));
        Add(Answers, 'VT_DATE_FL_AGAIN=' + After(Cell(787, true, 'pair')));
        Observer.Observe('Virtual_DATE', Answers);
        Observer.Expect('Virtual_DATE', 'VT_DATE_FS=ok VT_DATE_FS_AGAIN=ok VT_DATE_FN=ok VT_DATE_FN_AGAIN=ok VT_DATE_FD=ok VT_DATE_FD_AGAIN=ok VT_DATE_FL=ok VT_DATE_FL_AGAIN=ok');
        Observer.Verify();
    end;

    [Test]
    procedure Virtual_FIELD()
    var
        Answers: Text;
    begin
        Add(Answers, 'VT_FIELD_FS=' + After(Cell(788, false, 'pair')));
        Add(Answers, 'VT_FIELD_FS_AGAIN=' + After(Cell(789, true, 'pair')));
        Add(Answers, 'VT_FIELD_FN=' + After(Cell(790, false, 'pair')));
        Add(Answers, 'VT_FIELD_FN_AGAIN=' + After(Cell(791, true, 'pair')));
        Add(Answers, 'VT_FIELD_FD=' + After(Cell(792, false, 'pair')));
        Add(Answers, 'VT_FIELD_FD_AGAIN=' + After(Cell(793, true, 'pair')));
        Add(Answers, 'VT_FIELD_FL=' + After(Cell(794, false, 'pair')));
        Add(Answers, 'VT_FIELD_FL_AGAIN=' + After(Cell(795, true, 'pair')));
        Observer.Observe('Virtual_FIELD', Answers);
        Observer.Expect('Virtual_FIELD', 'VT_FIELD_FS=ok VT_FIELD_FS_AGAIN=ok VT_FIELD_FN=ok VT_FIELD_FN_AGAIN=ok VT_FIELD_FD=ok VT_FIELD_FD_AGAIN=ok VT_FIELD_FL=ok VT_FIELD_FL_AGAIN=ok');
        Observer.Verify();
    end;

    [Test]
    procedure Virtual_ALLOBJ()
    var
        Answers: Text;
    begin
        Add(Answers, 'VT_ALLOBJ_FS=' + After(Cell(796, false, 'pair')));
        Add(Answers, 'VT_ALLOBJ_FS_AGAIN=' + After(Cell(797, true, 'pair')));
        Add(Answers, 'VT_ALLOBJ_FN=' + After(Cell(798, false, 'pair')));
        Add(Answers, 'VT_ALLOBJ_FN_AGAIN=' + After(Cell(799, true, 'pair')));
        Add(Answers, 'VT_ALLOBJ_FD=' + After(Cell(800, false, 'pair')));
        Add(Answers, 'VT_ALLOBJ_FD_AGAIN=' + After(Cell(801, true, 'pair')));
        Add(Answers, 'VT_ALLOBJ_FL=' + After(Cell(802, false, 'pair')));
        Add(Answers, 'VT_ALLOBJ_FL_AGAIN=' + After(Cell(803, true, 'pair')));
        Observer.Observe('Virtual_ALLOBJ', Answers);
        Observer.Expect('Virtual_ALLOBJ', 'VT_ALLOBJ_FS=ok VT_ALLOBJ_FS_AGAIN=ok VT_ALLOBJ_FN=ok VT_ALLOBJ_FN_AGAIN=ok VT_ALLOBJ_FD=ok VT_ALLOBJ_FD_AGAIN=ok VT_ALLOBJ_FL=ok VT_ALLOBJ_FL_AGAIN=ok');
        Observer.Verify();
    end;

    [Test]
    procedure RowLimit_PLAIN1024()
    var
        Answers: Text;
    begin
        Add(Answers, 'PLAIN1024_FF=' + Cell(819, true, 'pair'));
        Add(Answers, 'PLAIN1024_FD=' + Cell(820, true, 'pair'));
        Add(Answers, 'PLAIN1024_FS=' + Cell(821, true, 'pair'));
        Observer.Observe('RowLimit_PLAIN1024', Answers);
        Observer.Expect('RowLimit_PLAIN1024', 'PLAIN1024_FF=true:ok PLAIN1024_FD=true:ok PLAIN1024_FS=true:ok');
        Observer.Verify();
    end;

    [Test]
    procedure RowLimit_PLAIN1025()
    var
        Answers: Text;
    begin
        Add(Answers, 'PLAIN1025_FF=' + Cell(822, true, 'pair'));
        Add(Answers, 'PLAIN1025_FD=' + Cell(823, true, 'pair'));
        Add(Answers, 'PLAIN1025_FS=' + Cell(824, true, 'pair'));
        Observer.Observe('RowLimit_PLAIN1025', Answers);
        Observer.Expect('RowLimit_PLAIN1025', 'PLAIN1025_FF=true:R PLAIN1025_FD=true:R PLAIN1025_FS=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure RowLimit_WIDE1024()
    var
        Answers: Text;
    begin
        Add(Answers, 'WIDE1024_FF=' + Cell(825, true, 'pair'));
        Add(Answers, 'WIDE1024_FD=' + Cell(826, true, 'pair'));
        Add(Answers, 'WIDE1024_FS=' + Cell(827, true, 'pair'));
        Observer.Observe('RowLimit_WIDE1024', Answers);
        Observer.Expect('RowLimit_WIDE1024', 'WIDE1024_FF=true:ok WIDE1024_FD=true:ok WIDE1024_FS=true:ok');
        Observer.Verify();
    end;

    [Test]
    procedure RowLimit_WIDE2000()
    var
        Answers: Text;
    begin
        Add(Answers, 'WIDE2000_FF=' + Cell(828, true, 'pair'));
        Add(Answers, 'WIDE2000_FD=' + Cell(829, true, 'pair'));
        Add(Answers, 'WIDE2000_FS=' + Cell(830, true, 'pair'));
        Observer.Observe('RowLimit_WIDE2000', Answers);
        Observer.Expect('RowLimit_WIDE2000', 'WIDE2000_FF=true:R WIDE2000_FD=true:R WIDE2000_FS=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure RowLimit_SameFindFirstTwice()
    var
        Answers: Text;
    begin
        Add(Answers, 'TWICE5000_FF=' + Cell(831, true, 'pair'));
        Observer.Observe('RowLimit_SameFindFirstTwice', Answers);
        Observer.Expect('RowLimit_SameFindFirstTwice', 'TWICE5000_FF=true:ok');
        Observer.Verify();
    end;

    [Test]
    procedure FindLastAndGet_HALF1000()
    var
        Answers: Text;
    begin
        Add(Answers, 'HALF1000_FL=' + Cell(832, true, 'pair'));
        Add(Answers, 'HALF1000_GT1=' + Cell(833, true, 'pair'));
        Add(Answers, 'HALF1000_GT500=' + Cell(834, true, 'pair'));
        Add(Answers, 'HALF1000_GT900=' + Cell(835, true, 'pair'));
        Observer.Observe('FindLastAndGet_HALF1000', Answers);
        Observer.Expect('FindLastAndGet_HALF1000', 'HALF1000_FL=true:R HALF1000_GT1=true:R HALF1000_GT500=true:R HALF1000_GT900=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure FindLastAndGet_END5000()
    var
        Answers: Text;
    begin
        Add(Answers, 'END5000_FL=' + Cell(836, true, 'pair'));
        Add(Answers, 'END5000_GT1=' + Cell(837, true, 'pair'));
        Add(Answers, 'END5000_GT3000=' + Cell(838, true, 'pair'));
        Observer.Observe('FindLastAndGet_END5000', Answers);
        Observer.Expect('FindLastAndGet_END5000', 'END5000_FL=true:R END5000_GT1=true:R END5000_GT3000=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure FindLastAndGet_END1000()
    var
        Answers: Text;
    begin
        Add(Answers, 'END1000_FL=' + Cell(839, true, 'pair'));
        Add(Answers, 'END1000_GT1=' + Cell(840, true, 'pair'));
        Add(Answers, 'END1000_GT900=' + Cell(841, true, 'pair'));
        Observer.Observe('FindLastAndGet_END1000', Answers);
        Observer.Expect('FindLastAndGet_END1000', 'END1000_FL=true:R END1000_GT1=true:R END1000_GT900=true:R');
        Observer.Verify();
    end;
}
#endif
