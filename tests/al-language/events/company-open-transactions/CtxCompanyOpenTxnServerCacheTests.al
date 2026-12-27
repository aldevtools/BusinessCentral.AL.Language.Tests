// Which read at company open starts the transaction: a read that the server data cache cannot answer does, and a later set of
// TransactionType::Update in another subscriber then raises. A cached read does not.
// Each cell has its own table ("LT CTX SC 001" and on, XApp A) and one new session. A cell runs in this order:
// seed the table, commit, the earlier read of the cell in this session (if it has one), commit, the write between (if it has one),
// commit, StartSession. In the new session XApp A does the later read and the subscriber of this app sets Update.
// Answers: ok = the set succeeds, R = it raises DB:CannotChangeTransactionType. Where the answer is value:ok, value is what the later read returned.
// Reads: CN Count, IE IsEmpty, GT Get(1), GM Get(99), FF FindFirst, FL FindLast, FD Find('-'), FN FindSet and Next to the end, FS FindSet.
// Variants: KEEP and DROP a filter that keeps or drops the row, KEY2 another current key, LOADF SetLoadFields, RU ReadUncommitted,
// UPDL UpdLock, LOCKT LockTable, MARK MarkedOnly, CC ChangeCompany to the own company, RREF a RecordRef, BROWSE and SNAP the transaction type.
// BC result: measured on BC 28.5 and 29.0 as a standalone app.
// BC 28 and later only, for the reason given in CtxCompanyOpenTxnTests.al.
#if BC28PLUS
codeunit 99504 "LT CTX Server Cache Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Ops: Codeunit "LT CTX XA Cache Ops";

    local procedure Add(var Answers: Text; Answer: Text)
    begin
        if Answers <> '' then
            Answers += ' ';
        Answers += Answer;
    end;

    // Keeps only ok or R of a value:ok answer.
    local procedure After(Answer: Text): Text
    begin
        if Answer.StartsWith('?') then
            exit(Answer);
        exit(Answer.Substring(Answer.LastIndexOf(':') + 1));
    end;

    local procedure Prepare(N: Integer; Earlier: Boolean)
    begin
        Ops.Seed(N);
        Commit();
        if Earlier then begin
            ClearLastError();
            Ops.LockEarly(N);
            if not TryEarlier(N) then
                Error('The earlier read of cell %1 failed: %2', N, GetLastErrorText());
            Commit();
            if TryDefaultType() then;
        end;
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

    local procedure Cell(N: Integer; Earlier: Boolean; Ev: Text): Text
    var
        Cells: Codeunit "LT CTX Cell";
        Op: Text;
        Val: Text;
    begin
        Prepare(N, Earlier);
        Ops.Between(N);
        Commit();
        Op := 'PL:' + Format(N);
        case Ev of
            'OPEN':
                Val := Cells.Measure(Op, 'TXU', '', '', '');
            'COMPL':
                Val := Cells.Measure('', '', Op, 'TXU', '');
            'LOGIN':
                Val := Cells.MeasureLogin(Op, 'TXU');
        end;
        exit(Answer(Val, Op));
    end;

    local procedure SameOpen(N: Integer): Text
    var
        Cells: Codeunit "LT CTX Cell";
    begin
        Prepare(N, false);
        exit(Answer(Cells.Measure(StrSubstNo('PE:%1,COMMIT,PL:%1', N), 'TXU', '', '', ''), 'PL:' + Format(N)));
    end;

    local procedure EarlierSession(N: Integer): Text
    var
        Cells: Codeunit "LT CTX Cell";
        Val: Text;
    begin
        Prepare(N, false);
        Val := Cells.Measure('PE:' + Format(N), '', '', '', '');
        if not Val.Contains('PE:' + Format(N) + '=') then
            exit('?' + Val);
        exit(Answer(Cells.Measure('PL:' + Format(N), 'TXU', '', '', ''), 'PL:' + Format(N)));
    end;

    // value:ok or value:R; anything else is returned whole behind a question mark.
    local procedure Answer(Val: Text; Op: Text): Text
    var
        Read: Text;
        P: Integer;
    begin
        P := Val.IndexOf(Op + '=');
        if P = 0 then
            exit('?' + Val);
        Read := Val.Substring(P + StrLen(Op) + 1);
        Read := Read.Substring(1, Read.IndexOf(';') - 1);
        if Val.Contains(' TXU=ok') then
            exit(Read + ':ok');
        if Val.Contains(' TXU=E:DB:CannotChangeTransactionType') then
            exit(Read + ':R');
        exit('?' + Val);
    end;

    // A new session reads in the OnCompanyOpen subscriber and the same subscriber sets Update; then a second new session does the same.
    // Adds label=ok or label=R for each of the two sessions.
    local procedure TwoSessions(N: Integer; Label: Text; var First: Text; var Second: Text)
    begin
        Prepare(N, false);
        Add(First, Label + '=' + OneSession(N));
        Add(Second, Label + '=' + OneSession(N));
    end;

    local procedure OneSession(N: Integer): Text
    var
        Cells: Codeunit "LT CTX Cell";
        Op: Text;
        Val: Text;
    begin
        Op := 'PL:' + Format(N);
        Val := Cells.Measure(Op + ',TXU', '', '', '', '');
        if Val.Contains(Op + '=E:') then
            exit('?' + Val);
        exit(After(Answer(Val, Op)));
    end;

    // The parent takes an UpdLock FindSet at company open, a second subscriber starts a child session (and sleeps),
    // the child takes the same lock and sets Update. Returns what both sessions logged.
    local procedure Wait(N: Integer; Sleep3000: Boolean): Text
    var
        Cells: Codeunit "LT CTX Cell";
        Parent: Text;
        Op: Text;
        Val: Text;
    begin
        Prepare(N, false);
        Op := 'PG:' + Format(N);
        Parent := 'SESSION,CHILDDONE,W';
        if Sleep3000 then
            Parent := 'SESSION,SLEEP,CHILDDONE,W';
        Val := Cells.Measure(Op + ',W', Parent, '', '', Op + ',W,TXU');
        exit(Val);
    end;

    [Test]
    procedure Pair_Earlier_NONE()
    var
        Answers: Text;
    begin
        Add(Answers, 'CN=' + After(Cell(1, false, 'OPEN')));
        Add(Answers, 'IE=' + After(Cell(2, false, 'OPEN')));
        Add(Answers, 'GT=' + After(Cell(3, false, 'OPEN')));
        Add(Answers, 'GM=' + After(Cell(4, false, 'OPEN')));
        Add(Answers, 'FF=' + After(Cell(5, false, 'OPEN')));
        Add(Answers, 'FL=' + After(Cell(6, false, 'OPEN')));
        Add(Answers, 'FD=' + After(Cell(7, false, 'OPEN')));
        Add(Answers, 'FN=' + After(Cell(8, false, 'OPEN')));
        Add(Answers, 'FS=' + After(Cell(9, false, 'OPEN')));
        Observer.Observe('Pair_Earlier_NONE', Answers);
        Observer.Expect('Pair_Earlier_NONE', 'CN=R IE=R GT=R GM=R FF=R FL=R FD=R FN=R FS=R');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_Earlier_CN()
    var
        Answers: Text;
    begin
        Add(Answers, 'CN=' + After(Cell(10, true, 'OPEN')));
        Add(Answers, 'IE=' + After(Cell(11, true, 'OPEN')));
        Add(Answers, 'GT=' + After(Cell(12, true, 'OPEN')));
        Add(Answers, 'GM=' + After(Cell(13, true, 'OPEN')));
        Add(Answers, 'FF=' + After(Cell(14, true, 'OPEN')));
        Add(Answers, 'FL=' + After(Cell(15, true, 'OPEN')));
        Add(Answers, 'FD=' + After(Cell(16, true, 'OPEN')));
        Add(Answers, 'FN=' + After(Cell(17, true, 'OPEN')));
        Add(Answers, 'FS=' + After(Cell(18, true, 'OPEN')));
        Observer.Observe('Pair_Earlier_CN', Answers);
        Observer.Expect('Pair_Earlier_CN', 'CN=ok IE=ok GT=R GM=R FF=R FL=R FD=R FN=R FS=R');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_Earlier_IE()
    var
        Answers: Text;
    begin
        Add(Answers, 'CN=' + After(Cell(19, true, 'OPEN')));
        Add(Answers, 'IE=' + After(Cell(20, true, 'OPEN')));
        Add(Answers, 'GT=' + After(Cell(21, true, 'OPEN')));
        Add(Answers, 'GM=' + After(Cell(22, true, 'OPEN')));
        Add(Answers, 'FF=' + After(Cell(23, true, 'OPEN')));
        Add(Answers, 'FL=' + After(Cell(24, true, 'OPEN')));
        Add(Answers, 'FD=' + After(Cell(25, true, 'OPEN')));
        Add(Answers, 'FN=' + After(Cell(26, true, 'OPEN')));
        Add(Answers, 'FS=' + After(Cell(27, true, 'OPEN')));
        Observer.Observe('Pair_Earlier_IE', Answers);
        Observer.Expect('Pair_Earlier_IE', 'CN=R IE=ok GT=R GM=R FF=R FL=R FD=R FN=R FS=R');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_Earlier_GT()
    var
        Answers: Text;
    begin
        Add(Answers, 'CN=' + After(Cell(28, true, 'OPEN')));
        Add(Answers, 'IE=' + After(Cell(29, true, 'OPEN')));
        Add(Answers, 'GT=' + After(Cell(30, true, 'OPEN')));
        Add(Answers, 'GM=' + After(Cell(31, true, 'OPEN')));
        Add(Answers, 'FF=' + After(Cell(32, true, 'OPEN')));
        Add(Answers, 'FL=' + After(Cell(33, true, 'OPEN')));
        Add(Answers, 'FD=' + After(Cell(34, true, 'OPEN')));
        Add(Answers, 'FN=' + After(Cell(35, true, 'OPEN')));
        Add(Answers, 'FS=' + After(Cell(36, true, 'OPEN')));
        Observer.Observe('Pair_Earlier_GT', Answers);
        Observer.Expect('Pair_Earlier_GT', 'CN=R IE=R GT=ok GM=R FF=R FL=R FD=R FN=R FS=R');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_Earlier_GM()
    var
        Answers: Text;
    begin
        Add(Answers, 'CN=' + After(Cell(37, true, 'OPEN')));
        Add(Answers, 'IE=' + After(Cell(38, true, 'OPEN')));
        Add(Answers, 'GT=' + After(Cell(39, true, 'OPEN')));
        Add(Answers, 'GM=' + After(Cell(40, true, 'OPEN')));
        Add(Answers, 'FF=' + After(Cell(41, true, 'OPEN')));
        Add(Answers, 'FL=' + After(Cell(42, true, 'OPEN')));
        Add(Answers, 'FD=' + After(Cell(43, true, 'OPEN')));
        Add(Answers, 'FN=' + After(Cell(44, true, 'OPEN')));
        Add(Answers, 'FS=' + After(Cell(45, true, 'OPEN')));
        Observer.Observe('Pair_Earlier_GM', Answers);
        Observer.Expect('Pair_Earlier_GM', 'CN=R IE=R GT=R GM=ok FF=R FL=R FD=R FN=R FS=R');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_Earlier_FF()
    var
        Answers: Text;
    begin
        Add(Answers, 'CN=' + After(Cell(46, true, 'OPEN')));
        Add(Answers, 'IE=' + After(Cell(47, true, 'OPEN')));
        Add(Answers, 'GT=' + After(Cell(48, true, 'OPEN')));
        Add(Answers, 'GM=' + After(Cell(49, true, 'OPEN')));
        Add(Answers, 'FF=' + After(Cell(50, true, 'OPEN')));
        Add(Answers, 'FL=' + After(Cell(51, true, 'OPEN')));
        Add(Answers, 'FD=' + After(Cell(52, true, 'OPEN')));
        Add(Answers, 'FN=' + After(Cell(53, true, 'OPEN')));
        Add(Answers, 'FS=' + After(Cell(54, true, 'OPEN')));
        Observer.Observe('Pair_Earlier_FF', Answers);
        Observer.Expect('Pair_Earlier_FF', 'CN=R IE=ok GT=R GM=R FF=ok FL=R FD=R FN=R FS=R');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_Earlier_FL()
    var
        Answers: Text;
    begin
        Add(Answers, 'CN=' + After(Cell(55, true, 'OPEN')));
        Add(Answers, 'IE=' + After(Cell(56, true, 'OPEN')));
        Add(Answers, 'GT=' + After(Cell(57, true, 'OPEN')));
        Add(Answers, 'GM=' + After(Cell(58, true, 'OPEN')));
        Add(Answers, 'FF=' + After(Cell(59, true, 'OPEN')));
        Add(Answers, 'FL=' + After(Cell(60, true, 'OPEN')));
        Add(Answers, 'FD=' + After(Cell(61, true, 'OPEN')));
        Add(Answers, 'FN=' + After(Cell(62, true, 'OPEN')));
        Add(Answers, 'FS=' + After(Cell(63, true, 'OPEN')));
        Observer.Observe('Pair_Earlier_FL', Answers);
        Observer.Expect('Pair_Earlier_FL', 'CN=R IE=ok GT=R GM=R FF=R FL=ok FD=R FN=R FS=R');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_Earlier_FD()
    var
        Answers: Text;
    begin
        Add(Answers, 'CN=' + After(Cell(64, true, 'OPEN')));
        Add(Answers, 'IE=' + After(Cell(65, true, 'OPEN')));
        Add(Answers, 'GT=' + After(Cell(66, true, 'OPEN')));
        Add(Answers, 'GM=' + After(Cell(67, true, 'OPEN')));
        Add(Answers, 'FF=' + After(Cell(68, true, 'OPEN')));
        Add(Answers, 'FL=' + After(Cell(69, true, 'OPEN')));
        Add(Answers, 'FD=' + After(Cell(70, true, 'OPEN')));
        Add(Answers, 'FN=' + After(Cell(71, true, 'OPEN')));
        Add(Answers, 'FS=' + After(Cell(72, true, 'OPEN')));
        Observer.Observe('Pair_Earlier_FD', Answers);
        Observer.Expect('Pair_Earlier_FD', 'CN=R IE=ok GT=R GM=R FF=R FL=R FD=R FN=R FS=R');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_Earlier_FN()
    var
        Answers: Text;
    begin
        Add(Answers, 'CN=' + After(Cell(73, true, 'OPEN')));
        Add(Answers, 'IE=' + After(Cell(74, true, 'OPEN')));
        Add(Answers, 'GT=' + After(Cell(75, true, 'OPEN')));
        Add(Answers, 'GM=' + After(Cell(76, true, 'OPEN')));
        Add(Answers, 'FF=' + After(Cell(77, true, 'OPEN')));
        Add(Answers, 'FL=' + After(Cell(78, true, 'OPEN')));
        Add(Answers, 'FD=' + After(Cell(79, true, 'OPEN')));
        Add(Answers, 'FN=' + After(Cell(80, true, 'OPEN')));
        Add(Answers, 'FS=' + After(Cell(81, true, 'OPEN')));
        Observer.Observe('Pair_Earlier_FN', Answers);
        Observer.Expect('Pair_Earlier_FN', 'CN=ok IE=ok GT=R GM=R FF=ok FL=R FD=ok FN=ok FS=ok');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_Earlier_FS()
    var
        Answers: Text;
    begin
        Add(Answers, 'CN=' + After(Cell(82, true, 'OPEN')));
        Add(Answers, 'IE=' + After(Cell(83, true, 'OPEN')));
        Add(Answers, 'GT=' + After(Cell(84, true, 'OPEN')));
        Add(Answers, 'GM=' + After(Cell(85, true, 'OPEN')));
        Add(Answers, 'FF=' + After(Cell(86, true, 'OPEN')));
        Add(Answers, 'FL=' + After(Cell(87, true, 'OPEN')));
        Add(Answers, 'FD=' + After(Cell(88, true, 'OPEN')));
        Add(Answers, 'FN=' + After(Cell(89, true, 'OPEN')));
        Add(Answers, 'FS=' + After(Cell(90, true, 'OPEN')));
        Observer.Observe('Pair_Earlier_FS', Answers);
        Observer.Expect('Pair_Earlier_FS', 'CN=R IE=ok GT=R GM=R FF=R FL=R FD=R FN=R FS=R');
        Observer.Verify();
    end;

    [Test]
    procedure SameSubscriber_CommitBetween()
    var
        Answers: Text;
    begin
        Add(Answers, 'SAME_CN=' + SameOpen(197));
        Add(Answers, 'SAME_FF=' + SameOpen(198));
        Add(Answers, 'SAME_FL=' + SameOpen(199));
        Add(Answers, 'SAME_IE=' + SameOpen(200));
        Add(Answers, 'SAME_GT=' + SameOpen(201));
        Add(Answers, 'SAME_FS=' + SameOpen(202));
        Add(Answers, 'SAME_CN_FF=' + SameOpen(203));
        Add(Answers, 'SAME_FD=' + SameOpen(204));
        Add(Answers, 'SAME_FS2=' + SameOpen(205));
        Observer.Observe('SameSubscriber_CommitBetween', Answers);
        Observer.Expect('SameSubscriber_CommitBetween', 'SAME_CN=1:ok SAME_FF=true:ok SAME_FL=true:ok SAME_IE=false:ok SAME_GT=true:ok SAME_FS=true:ok SAME_CN_FF=true:R SAME_FD=true:ok SAME_FS2=true:ok');
        Observer.Verify();
    end;

    [Test]
    procedure EarlierSession_SameRead()
    var
        Answers: Text;
    begin
        Add(Answers, 'SESS_CN=' + EarlierSession(206));
        Add(Answers, 'SESS_FF=' + EarlierSession(207));
        Add(Answers, 'SESS_FL=' + EarlierSession(208));
        Add(Answers, 'SESS_IE=' + EarlierSession(209));
        Add(Answers, 'SESS_GT=' + EarlierSession(210));
        Add(Answers, 'SESS_FS=' + EarlierSession(211));
        Add(Answers, 'SESS_CN_FF=' + EarlierSession(212));
        Add(Answers, 'SESS_FD=' + EarlierSession(213));
        Add(Answers, 'SESS_FS2=' + EarlierSession(214));
        Observer.Observe('EarlierSession_SameRead', Answers);
        Observer.Expect('EarlierSession_SameRead', 'SESS_CN=1:ok SESS_FF=true:ok SESS_FL=true:ok SESS_IE=false:ok SESS_GT=true:ok SESS_FS=true:R SESS_CN_FF=true:R SESS_FD=true:R SESS_FS2=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure ReadToEnd_2Rows()
    var
        Answers: Text;
    begin
        Add(Answers, '2_FN_CN=' + Cell(262, true, 'OPEN'));
        Add(Answers, '2_FN_IE=' + Cell(263, true, 'OPEN'));
        Add(Answers, '2_FN_FF=' + Cell(264, true, 'OPEN'));
        Add(Answers, '2_FN_FL=' + Cell(265, true, 'OPEN'));
        Add(Answers, '2_FN_FD=' + Cell(266, true, 'OPEN'));
        Add(Answers, '2_FN_FN=' + Cell(267, true, 'OPEN'));
        Add(Answers, '2_FN_FS=' + Cell(268, true, 'OPEN'));
        Add(Answers, '2_FN_GT=' + Cell(269, true, 'OPEN'));
        Add(Answers, '2_FS_CN=' + Cell(270, true, 'OPEN'));
        Add(Answers, '2_FS_IE=' + Cell(271, true, 'OPEN'));
        Add(Answers, '2_FS_FF=' + Cell(272, true, 'OPEN'));
        Add(Answers, '2_FS_FS=' + Cell(273, true, 'OPEN'));
        Add(Answers, '2_FD_IE=' + Cell(274, true, 'OPEN'));
        Add(Answers, '2_FD_FD=' + Cell(275, true, 'OPEN'));
        Observer.Observe('ReadToEnd_2Rows', Answers);
        Observer.Expect('ReadToEnd_2Rows', '2_FN_CN=2:ok 2_FN_IE=false:ok 2_FN_FF=true:ok 2_FN_FL=true:R 2_FN_FD=true:ok 2_FN_FN=true:ok 2_FN_FS=true:ok 2_FN_GT=true:R 2_FS_CN=2:R 2_FS_IE=false:ok 2_FS_FF=true:R 2_FS_FS=true:R 2_FD_IE=false:ok 2_FD_FD=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure ReadToEnd_200Rows()
    var
        Answers: Text;
    begin
        Add(Answers, '200_FN_CN=' + Cell(276, true, 'OPEN'));
        Add(Answers, '200_FN_IE=' + Cell(277, true, 'OPEN'));
        Add(Answers, '200_FN_FF=' + Cell(278, true, 'OPEN'));
        Add(Answers, '200_FN_FL=' + Cell(279, true, 'OPEN'));
        Add(Answers, '200_FN_FD=' + Cell(280, true, 'OPEN'));
        Add(Answers, '200_FN_FN=' + Cell(281, true, 'OPEN'));
        Add(Answers, '200_FN_FS=' + Cell(282, true, 'OPEN'));
        Add(Answers, '200_FN_GT=' + Cell(283, true, 'OPEN'));
        Add(Answers, '200_FS_CN=' + Cell(284, true, 'OPEN'));
        Add(Answers, '200_FS_IE=' + Cell(285, true, 'OPEN'));
        Add(Answers, '200_FS_FF=' + Cell(286, true, 'OPEN'));
        Add(Answers, '200_FS_FS=' + Cell(287, true, 'OPEN'));
        Add(Answers, '200_FD_IE=' + Cell(288, true, 'OPEN'));
        Add(Answers, '200_FD_FD=' + Cell(289, true, 'OPEN'));
        Observer.Observe('ReadToEnd_200Rows', Answers);
        Observer.Expect('ReadToEnd_200Rows', '200_FN_CN=200:ok 200_FN_IE=false:ok 200_FN_FF=true:ok 200_FN_FL=true:R 200_FN_FD=true:ok 200_FN_FN=true:ok 200_FN_FS=true:ok 200_FN_GT=true:R 200_FS_CN=200:R 200_FS_IE=false:ok 200_FS_FF=true:R 200_FS_FS=true:R 200_FD_IE=false:ok 200_FD_FD=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure EarlierVariant_ThenPlainRead()
    var
        Answers: Text;
    begin
        Add(Answers, 'KEEP_CN=' + Cell(91, true, 'OPEN'));
        Add(Answers, 'KEEP_FF=' + Cell(92, true, 'OPEN'));
        Add(Answers, 'KEEP_FL=' + Cell(93, true, 'OPEN'));
        Add(Answers, 'DROP_CN=' + Cell(94, true, 'OPEN'));
        Add(Answers, 'DROP_FF=' + Cell(95, true, 'OPEN'));
        Add(Answers, 'DROP_FL=' + Cell(96, true, 'OPEN'));
        Add(Answers, 'KEY2_CN=' + Cell(97, true, 'OPEN'));
        Add(Answers, 'KEY2_FF=' + Cell(98, true, 'OPEN'));
        Add(Answers, 'KEY2_FL=' + Cell(99, true, 'OPEN'));
        Add(Answers, 'LOADF_CN=' + Cell(100, true, 'OPEN'));
        Add(Answers, 'LOADF_FF=' + Cell(101, true, 'OPEN'));
        Add(Answers, 'LOADF_FL=' + Cell(102, true, 'OPEN'));
        Add(Answers, 'RU_CN=' + Cell(103, true, 'OPEN'));
        Add(Answers, 'RU_FF=' + Cell(104, true, 'OPEN'));
        Add(Answers, 'RU_FL=' + Cell(105, true, 'OPEN'));
        Add(Answers, 'UPDL_CN=' + Cell(106, true, 'OPEN'));
        Add(Answers, 'UPDL_FF=' + Cell(107, true, 'OPEN'));
        Add(Answers, 'UPDL_FL=' + Cell(108, true, 'OPEN'));
        Add(Answers, 'LOCKT_CN=' + Cell(109, true, 'OPEN'));
        Add(Answers, 'LOCKT_FF=' + Cell(110, true, 'OPEN'));
        Add(Answers, 'LOCKT_FL=' + Cell(111, true, 'OPEN'));
        Add(Answers, 'MARK_CN=' + Cell(112, true, 'OPEN'));
        Add(Answers, 'MARK_FF=' + Cell(113, true, 'OPEN'));
        Add(Answers, 'MARK_FL=' + Cell(114, true, 'OPEN'));
        Add(Answers, 'CC_CN=' + Cell(115, true, 'OPEN'));
        Add(Answers, 'CC_FF=' + Cell(116, true, 'OPEN'));
        Add(Answers, 'CC_FL=' + Cell(117, true, 'OPEN'));
        Add(Answers, 'RREF_CN=' + Cell(118, true, 'OPEN'));
        Add(Answers, 'RREF_FF=' + Cell(119, true, 'OPEN'));
        Add(Answers, 'RREF_FL=' + Cell(120, true, 'OPEN'));
        Add(Answers, 'BROWSE_CN=' + Cell(121, true, 'OPEN'));
        Add(Answers, 'BROWSE_FF=' + Cell(122, true, 'OPEN'));
        Add(Answers, 'BROWSE_FL=' + Cell(123, true, 'OPEN'));
        Add(Answers, 'SNAP_CN=' + Cell(124, true, 'OPEN'));
        Add(Answers, 'SNAP_FF=' + Cell(125, true, 'OPEN'));
        Add(Answers, 'SNAP_FL=' + Cell(126, true, 'OPEN'));
        Observer.Observe('EarlierVariant_ThenPlainRead', Answers);
        Observer.Expect('EarlierVariant_ThenPlainRead', 'KEEP_CN=1:R KEEP_FF=true:R KEEP_FL=true:R DROP_CN=1:R DROP_FF=true:R DROP_FL=true:R KEY2_CN=1:ok KEY2_FF=true:R KEY2_FL=true:R LOADF_CN=1:ok LOADF_FF=true:ok LOADF_FL=true:ok RU_CN=1:R RU_FF=true:R RU_FL=true:R UPDL_CN=1:R UPDL_FF=true:R UPDL_FL=true:R LOCKT_CN=1:ok LOCKT_FF=true:ok LOCKT_FL=true:ok MARK_CN=1:R MARK_FF=true:R MARK_FL=true:R CC_CN=1:ok CC_FF=true:ok CC_FL=true:ok RREF_CN=1:ok RREF_FF=true:ok RREF_FL=true:ok BROWSE_CN=1:ok BROWSE_FF=true:ok BROWSE_FL=true:ok SNAP_CN=1:ok SNAP_FF=true:ok SNAP_FL=true:ok');
        Observer.Verify();
    end;

    [Test]
    procedure EarlierPlainCount_ThenVariant()
    var
        Answers: Text;
    begin
        Add(Answers, 'KEEP_CN=' + Cell(127, true, 'OPEN'));
        Add(Answers, 'KEEP_FF=' + Cell(128, true, 'OPEN'));
        Add(Answers, 'KEEP_FL=' + Cell(129, true, 'OPEN'));
        Add(Answers, 'DROP_CN=' + Cell(130, true, 'OPEN'));
        Add(Answers, 'DROP_FF=' + Cell(131, true, 'OPEN'));
        Add(Answers, 'DROP_FL=' + Cell(132, true, 'OPEN'));
        Add(Answers, 'KEY2_CN=' + Cell(133, true, 'OPEN'));
        Add(Answers, 'KEY2_FF=' + Cell(134, true, 'OPEN'));
        Add(Answers, 'KEY2_FL=' + Cell(135, true, 'OPEN'));
        Add(Answers, 'LOADF_CN=' + Cell(136, true, 'OPEN'));
        Add(Answers, 'LOADF_FF=' + Cell(137, true, 'OPEN'));
        Add(Answers, 'LOADF_FL=' + Cell(138, true, 'OPEN'));
        Add(Answers, 'RU_CN=' + Cell(139, true, 'OPEN'));
        Add(Answers, 'RU_FF=' + Cell(140, true, 'OPEN'));
        Add(Answers, 'RU_FL=' + Cell(141, true, 'OPEN'));
        Add(Answers, 'UPDL_CN=' + Cell(142, true, 'OPEN'));
        Add(Answers, 'UPDL_FF=' + Cell(143, true, 'OPEN'));
        Add(Answers, 'UPDL_FL=' + Cell(144, true, 'OPEN'));
        Add(Answers, 'LOCKT_CN=' + Cell(145, true, 'OPEN'));
        Add(Answers, 'LOCKT_FF=' + Cell(146, true, 'OPEN'));
        Add(Answers, 'LOCKT_FL=' + Cell(147, true, 'OPEN'));
        Add(Answers, 'MARK_CN=' + Cell(148, true, 'OPEN'));
        Add(Answers, 'MARK_FF=' + Cell(149, true, 'OPEN'));
        Add(Answers, 'MARK_FL=' + Cell(150, true, 'OPEN'));
        Add(Answers, 'CC_CN=' + Cell(151, true, 'OPEN'));
        Add(Answers, 'CC_FF=' + Cell(152, true, 'OPEN'));
        Add(Answers, 'CC_FL=' + Cell(153, true, 'OPEN'));
        Add(Answers, 'RREF_CN=' + Cell(154, true, 'OPEN'));
        Add(Answers, 'RREF_FF=' + Cell(155, true, 'OPEN'));
        Add(Answers, 'RREF_FL=' + Cell(156, true, 'OPEN'));
        Add(Answers, 'BROWSE_CN=' + Cell(157, true, 'OPEN'));
        Add(Answers, 'BROWSE_FF=' + Cell(158, true, 'OPEN'));
        Add(Answers, 'BROWSE_FL=' + Cell(159, true, 'OPEN'));
        Add(Answers, 'SNAP_CN=' + Cell(160, true, 'OPEN'));
        Add(Answers, 'SNAP_FF=' + Cell(161, true, 'OPEN'));
        Add(Answers, 'SNAP_FL=' + Cell(162, true, 'OPEN'));
        Observer.Observe('EarlierPlainCount_ThenVariant', Answers);
        Observer.Expect('EarlierPlainCount_ThenVariant', 'KEEP_CN=1:R KEEP_FF=true:R KEEP_FL=true:R DROP_CN=0:R DROP_FF=false:R DROP_FL=false:R KEY2_CN=1:ok KEY2_FF=true:R KEY2_FL=true:R LOADF_CN=1:ok LOADF_FF=true:ok LOADF_FL=true:ok RU_CN=1:R RU_FF=true:R RU_FL=true:R UPDL_CN=1:R UPDL_FF=true:R UPDL_FL=true:R LOCKT_CN=1:R LOCKT_FF=true:R LOCKT_FL=true:R MARK_CN=1:R MARK_FF=true:R MARK_FL=true:R CC_CN=1:ok CC_FF=true:ok CC_FL=true:ok RREF_CN=1:ok RREF_FF=true:ok RREF_FL=true:ok BROWSE_CN=1:ok BROWSE_FF=true:ok BROWSE_FL=true:ok SNAP_CN=1:R SNAP_FF=true:R SNAP_FL=true:R');
        Observer.Verify();
    end;

    [Test]
    procedure CommittedWriteBetween()
    var
        Answers: Text;
    begin
        Add(Answers, 'INS_CN=' + Cell(163, true, 'OPEN'));
        Add(Answers, 'INS_FF=' + Cell(164, true, 'OPEN'));
        Add(Answers, 'INS_FL=' + Cell(165, true, 'OPEN'));
        Add(Answers, 'INS_IE=' + Cell(166, true, 'OPEN'));
        Add(Answers, 'INS_GT=' + Cell(167, true, 'OPEN'));
        Add(Answers, 'INS_FS=' + Cell(168, true, 'OPEN'));
        Add(Answers, 'MOD_CN=' + Cell(169, true, 'OPEN'));
        Add(Answers, 'MOD_FF=' + Cell(170, true, 'OPEN'));
        Add(Answers, 'MOD_FL=' + Cell(171, true, 'OPEN'));
        Add(Answers, 'MOD_IE=' + Cell(172, true, 'OPEN'));
        Add(Answers, 'MOD_GT=' + Cell(173, true, 'OPEN'));
        Add(Answers, 'MOD_FS=' + Cell(174, true, 'OPEN'));
        Add(Answers, 'DEL_CN=' + Cell(175, true, 'OPEN'));
        Add(Answers, 'DEL_FF=' + Cell(176, true, 'OPEN'));
        Add(Answers, 'DEL_FL=' + Cell(177, true, 'OPEN'));
        Add(Answers, 'DEL_IE=' + Cell(178, true, 'OPEN'));
        Add(Answers, 'DEL_GT=' + Cell(179, true, 'OPEN'));
        Add(Answers, 'DEL_FS=' + Cell(180, true, 'OPEN'));
        Add(Answers, 'MOD2_GT=' + Cell(181, true, 'OPEN'));
        Add(Answers, 'MOD2_CN=' + Cell(182, true, 'OPEN'));
        Add(Answers, 'DEL2_GT=' + Cell(183, true, 'OPEN'));
        Add(Answers, 'DEL2_CN=' + Cell(184, true, 'OPEN'));
        Add(Answers, 'EMPTY1_CN=' + Cell(185, false, 'OPEN'));
        Add(Answers, 'EMPTY2_CN=' + Cell(186, true, 'OPEN'));
        Add(Answers, 'EMPTY1_FF=' + Cell(187, false, 'OPEN'));
        Add(Answers, 'EMPTY2_FF=' + Cell(188, true, 'OPEN'));
        Add(Answers, 'EMPTY1_FL=' + Cell(189, false, 'OPEN'));
        Add(Answers, 'EMPTY2_FL=' + Cell(190, true, 'OPEN'));
        Add(Answers, 'EMPTY1_IE=' + Cell(191, false, 'OPEN'));
        Add(Answers, 'EMPTY2_IE=' + Cell(192, true, 'OPEN'));
        Add(Answers, 'EMPTY1_GM=' + Cell(193, false, 'OPEN'));
        Add(Answers, 'EMPTY2_GM=' + Cell(194, true, 'OPEN'));
        Add(Answers, 'EMPTY1_FS=' + Cell(195, false, 'OPEN'));
        Add(Answers, 'EMPTY2_FS=' + Cell(196, true, 'OPEN'));
        Observer.Observe('CommittedWriteBetween', Answers);
        Observer.Expect('CommittedWriteBetween', 'INS_CN=2:R INS_FF=true:R INS_FL=true:R INS_IE=false:R INS_GT=true:ok INS_FS=true:R MOD_CN=1:R MOD_FF=true:R MOD_FL=true:R MOD_IE=false:R MOD_GT=true:R MOD_FS=true:R DEL_CN=0:R DEL_FF=false:R DEL_FL=false:R DEL_IE=true:R DEL_GT=false:ok DEL_FS=false:R MOD2_GT=true:ok MOD2_CN=2:R DEL2_GT=true:ok DEL2_CN=1:R EMPTY1_CN=0:R EMPTY2_CN=0:ok EMPTY1_FF=false:R EMPTY2_FF=false:ok EMPTY1_FL=false:R EMPTY2_FL=false:ok EMPTY1_IE=true:R EMPTY2_IE=true:ok EMPTY1_GM=false:R EMPTY2_GM=false:ok EMPTY1_FS=false:R EMPTY2_FS=false:ok');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRead_OPEN()
    var
        Answers: Text;
    begin
        Add(Answers, 'OPEN_1_CN_NO=' + Cell(215, false, 'OPEN'));
        Add(Answers, 'OPEN_1_CN_EQ=' + Cell(216, true, 'OPEN'));
        Add(Answers, 'OPEN_1_FF_NO=' + Cell(217, false, 'OPEN'));
        Add(Answers, 'OPEN_1_FF_EQ=' + Cell(218, true, 'OPEN'));
        Add(Answers, 'OPEN_2_CN_NO=' + Cell(219, false, 'OPEN'));
        Add(Answers, 'OPEN_2_CN_EQ=' + Cell(220, true, 'OPEN'));
        Add(Answers, 'OPEN_2_FF_NO=' + Cell(221, false, 'OPEN'));
        Add(Answers, 'OPEN_2_FF_EQ=' + Cell(222, true, 'OPEN'));
        Add(Answers, 'OPEN_50_CN_NO=' + Cell(223, false, 'OPEN'));
        Add(Answers, 'OPEN_50_CN_EQ=' + Cell(224, true, 'OPEN'));
        Add(Answers, 'OPEN_50_FF_NO=' + Cell(225, false, 'OPEN'));
        Add(Answers, 'OPEN_50_FF_EQ=' + Cell(226, true, 'OPEN'));
        Add(Answers, 'OPEN_UPDL=' + Cell(251, false, 'OPEN'));
        Add(Answers, 'OPEN_SNAP=' + Cell(252, false, 'OPEN'));
        Add(Answers, 'OPEN_GM=' + Cell(253, false, 'OPEN'));
        Observer.Observe('FirstRead_OPEN', Answers);
        Observer.Expect('FirstRead_OPEN', 'OPEN_1_CN_NO=1:R OPEN_1_CN_EQ=1:ok OPEN_1_FF_NO=true:R OPEN_1_FF_EQ=true:ok OPEN_2_CN_NO=2:R OPEN_2_CN_EQ=2:ok OPEN_2_FF_NO=true:R OPEN_2_FF_EQ=true:ok OPEN_50_CN_NO=50:R OPEN_50_CN_EQ=50:ok OPEN_50_FF_NO=true:R OPEN_50_FF_EQ=true:ok OPEN_UPDL=true:R OPEN_SNAP=1:R OPEN_GM=false:R');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRead_LOGIN()
    var
        Answers: Text;
    begin
        Add(Answers, 'LOGIN_1_CN_NO=' + Cell(227, false, 'LOGIN'));
        Add(Answers, 'LOGIN_1_CN_EQ=' + Cell(228, true, 'LOGIN'));
        Add(Answers, 'LOGIN_1_FF_NO=' + Cell(229, false, 'LOGIN'));
        Add(Answers, 'LOGIN_1_FF_EQ=' + Cell(230, true, 'LOGIN'));
        Add(Answers, 'LOGIN_2_CN_NO=' + Cell(231, false, 'LOGIN'));
        Add(Answers, 'LOGIN_2_CN_EQ=' + Cell(232, true, 'LOGIN'));
        Add(Answers, 'LOGIN_2_FF_NO=' + Cell(233, false, 'LOGIN'));
        Add(Answers, 'LOGIN_2_FF_EQ=' + Cell(234, true, 'LOGIN'));
        Add(Answers, 'LOGIN_50_CN_NO=' + Cell(235, false, 'LOGIN'));
        Add(Answers, 'LOGIN_50_CN_EQ=' + Cell(236, true, 'LOGIN'));
        Add(Answers, 'LOGIN_50_FF_NO=' + Cell(237, false, 'LOGIN'));
        Add(Answers, 'LOGIN_50_FF_EQ=' + Cell(238, true, 'LOGIN'));
        Add(Answers, 'LOGIN_UPDL=' + Cell(254, false, 'LOGIN'));
        Add(Answers, 'LOGIN_SNAP=' + Cell(255, false, 'LOGIN'));
        Add(Answers, 'LOGIN_GM=' + Cell(256, false, 'LOGIN'));
        Observer.Observe('FirstRead_LOGIN', Answers);
        Observer.Expect('FirstRead_LOGIN', 'LOGIN_1_CN_NO=1:ok LOGIN_1_CN_EQ=1:ok LOGIN_1_FF_NO=true:ok LOGIN_1_FF_EQ=true:ok LOGIN_2_CN_NO=2:ok LOGIN_2_CN_EQ=2:ok LOGIN_2_FF_NO=true:ok LOGIN_2_FF_EQ=true:ok LOGIN_50_CN_NO=50:ok LOGIN_50_CN_EQ=50:ok LOGIN_50_FF_NO=true:ok LOGIN_50_FF_EQ=true:ok LOGIN_UPDL=true:ok LOGIN_SNAP=1:ok LOGIN_GM=false:ok');
        Observer.Verify();
    end;

    [Test]
    procedure FirstRead_COMPL()
    var
        Answers: Text;
    begin
        Add(Answers, 'COMPL_1_CN_NO=' + Cell(239, false, 'COMPL'));
        Add(Answers, 'COMPL_1_CN_EQ=' + Cell(240, true, 'COMPL'));
        Add(Answers, 'COMPL_1_FF_NO=' + Cell(241, false, 'COMPL'));
        Add(Answers, 'COMPL_1_FF_EQ=' + Cell(242, true, 'COMPL'));
        Add(Answers, 'COMPL_2_CN_NO=' + Cell(243, false, 'COMPL'));
        Add(Answers, 'COMPL_2_CN_EQ=' + Cell(244, true, 'COMPL'));
        Add(Answers, 'COMPL_2_FF_NO=' + Cell(245, false, 'COMPL'));
        Add(Answers, 'COMPL_2_FF_EQ=' + Cell(246, true, 'COMPL'));
        Add(Answers, 'COMPL_50_CN_NO=' + Cell(247, false, 'COMPL'));
        Add(Answers, 'COMPL_50_CN_EQ=' + Cell(248, true, 'COMPL'));
        Add(Answers, 'COMPL_50_FF_NO=' + Cell(249, false, 'COMPL'));
        Add(Answers, 'COMPL_50_FF_EQ=' + Cell(250, true, 'COMPL'));
        Add(Answers, 'COMPL_UPDL=' + Cell(257, false, 'COMPL'));
        Add(Answers, 'COMPL_SNAP=' + Cell(258, false, 'COMPL'));
        Add(Answers, 'COMPL_GM=' + Cell(259, false, 'COMPL'));
        Observer.Observe('FirstRead_COMPL', Answers);
        Observer.Expect('FirstRead_COMPL', 'COMPL_1_CN_NO=1:ok COMPL_1_CN_EQ=1:ok COMPL_1_FF_NO=true:ok COMPL_1_FF_EQ=true:ok COMPL_2_CN_NO=2:ok COMPL_2_CN_EQ=2:ok COMPL_2_FF_NO=true:ok COMPL_2_FF_EQ=true:ok COMPL_50_CN_NO=50:ok COMPL_50_CN_EQ=50:ok COMPL_50_FF_NO=true:ok COMPL_50_FF_EQ=true:ok COMPL_UPDL=true:ok COMPL_SNAP=1:ok COMPL_GM=false:ok');
        Observer.Verify();
    end;

    [Test]
    procedure Wait_ChildSession_NoSleep()
    var
        Answers: Text;
    begin
        Add(Answers, Wait(260, false));
        Observer.Observe('Wait_ChildSession_NoSleep', Answers);
        Observer.Expect('Wait_ChildSession_NoSleep', 'A.OPEN: PG:260=true W=true; B.OPEN: SESSION=true CHILDDONE=false W=true; RUN: T=UpdateNoLocks W=false || CHILD: PG:260=true W=true TXU=E:DB:CannotChangeTransactionType;  || rows=0');
        Observer.Verify();
    end;

    [Test]
    procedure Wait_ChildSession_Sleep3000()
    var
        Answers: Text;
    begin
        Add(Answers, Wait(261, true));
        Observer.Observe('Wait_ChildSession_Sleep3000', Answers);
        Observer.Expect('Wait_ChildSession_Sleep3000', 'A.OPEN: PG:261=true W=true; B.OPEN: SESSION=true SLEEP= CHILDDONE=false W=true; RUN: T=UpdateNoLocks W=false || CHILD: PG:261=true W=true TXU=E:DB:CannotChangeTransactionType;  || rows=0');
        Observer.Verify();
    end;
    // A table that saw an insert and a delete, then the first Count, IsEmpty or FindSet of a new session: it raises.
    // In the second session the same read sets where the subscriber writes nothing, except FindSet that finds a row.
    // BC result: measured on BC 28.5 and 29.0 as a standalone app.
    // The starting session inserts, deletes, commits, inserts and commits.
    [Test]
    procedure InsDel_StarterTwoCommits()
    var
        First: Text;
        Second: Text;
    begin
        TwoSessions(290, 'CN', First, Second);
        TwoSessions(291, 'IE', First, Second);
        TwoSessions(292, 'FS', First, Second);
        Observer.Observe('InsDel_StarterTwoCommits', 'first: ' + First + ' | second: ' + Second);
        Observer.Expect('InsDel_StarterTwoCommits', 'first: CN=R IE=R FS=R | second: CN=ok IE=ok FS=R');
        Observer.Verify();
    end;

    // The starting session inserts, deletes, inserts and commits.
    [Test]
    procedure InsDel_StarterOneCommit()
    var
        First: Text;
        Second: Text;
    begin
        TwoSessions(293, 'CN', First, Second);
        TwoSessions(294, 'IE', First, Second);
        TwoSessions(295, 'FS', First, Second);
        Observer.Observe('InsDel_StarterOneCommit', 'first: ' + First + ' | second: ' + Second);
        Observer.Expect('InsDel_StarterOneCommit', 'first: CN=R IE=R FS=R | second: CN=ok IE=ok FS=R');
        Observer.Verify();
    end;

    // The starting session inserts, deletes and commits, so the table is empty.
    [Test]
    procedure InsDel_StarterLeftEmpty()
    var
        First: Text;
        Second: Text;
    begin
        TwoSessions(296, 'CN', First, Second);
        TwoSessions(297, 'IE', First, Second);
        TwoSessions(298, 'FS', First, Second);
        Observer.Observe('InsDel_StarterLeftEmpty', 'first: ' + First + ' | second: ' + Second);
        Observer.Expect('InsDel_StarterLeftEmpty', 'first: CN=R IE=R FS=R | second: CN=ok IE=ok FS=ok');
        Observer.Verify();
    end;

    // The subscriber itself inserts, deletes and commits before its read.
    [Test]
    procedure InsDel_SubscriberCommit()
    var
        First: Text;
        Second: Text;
    begin
        TwoSessions(299, 'CN', First, Second);
        TwoSessions(300, 'IE', First, Second);
        TwoSessions(301, 'FS', First, Second);
        Observer.Observe('InsDel_SubscriberCommit', 'first: ' + First + ' | second: ' + Second);
        Observer.Expect('InsDel_SubscriberCommit', 'first: CN=R IE=R FS=R | second: CN=R IE=R FS=R');
        Observer.Verify();
    end;

    // The subscriber itself inserts and deletes before its read, without a Commit.
    [Test]
    procedure InsDel_SubscriberNoCommit()
    var
        First: Text;
        Second: Text;
    begin
        TwoSessions(302, 'CN', First, Second);
        TwoSessions(303, 'IE', First, Second);
        TwoSessions(304, 'FS', First, Second);
        Observer.Observe('InsDel_SubscriberNoCommit', 'first: ' + First + ' | second: ' + Second);
        Observer.Expect('InsDel_SubscriberNoCommit', 'first: CN=R IE=R FS=R | second: CN=R IE=R FS=R');
        Observer.Verify();
    end;

    // Control: the starting session inserts one row and commits; NONE is the same subscriber without a read.
    [Test]
    procedure InsDel_Control()
    var
        First: Text;
        Second: Text;
    begin
        TwoSessions(305, 'CN', First, Second);
        TwoSessions(306, 'IE', First, Second);
        TwoSessions(307, 'FS', First, Second);
        TwoSessions(308, 'NONE', First, Second);
        Observer.Observe('InsDel_Control', 'first: ' + First + ' | second: ' + Second);
        Observer.Expect('InsDel_Control', 'first: CN=R IE=R FS=R NONE=ok | second: CN=ok IE=ok FS=R NONE=ok');
        Observer.Verify();
    end;
}
#endif
