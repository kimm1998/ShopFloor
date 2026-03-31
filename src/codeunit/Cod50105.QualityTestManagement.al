codeunit 50105 "Quality Test Management"
{
    procedure RegisterTestResult(ProductionOrderNo: Code[20]; OperationNo: Code[20]; TestCode: Code[20];
                              ItemNo: Code[20]; SerialNo: Code[50]; ResultType: Option;
                              PassFail: Option; Graded: Option; Measured: Decimal;
                              Comments: Text): Integer
    var
        QualityTestResult: Record "Quality Test Result";
    begin
        QualityTestResult.Init();
        QualityTestResult."Production Order No." := ProductionOrderNo;
        QualityTestResult."Operation No." := OperationNo;
        QualityTestResult."Test Code" := TestCode;
        QualityTestResult."Item No." := ItemNo;
        QualityTestResult."Serial No." := SerialNo;
        QualityTestResult.SetTestResult(ResultType, PassFail, Graded, Measured);
        QualityTestResult."Comments" := Comments;
        QualityTestResult.Insert(true);

        exit(QualityTestResult."Entry No.");
    end;

    procedure GetTestResultsForOrder(ProductionOrderNo: Code[20]; OperationNo: Code[20]; var QualityTestResult: Record "Quality Test Result")
    begin
        QualityTestResult.SetRange("Production Order No.", ProductionOrderNo);
        QualityTestResult.SetRange("Operation No.", OperationNo);
    end;

    procedure GetTestResultsForItem(ItemNo: Code[20]; SerialNo: Code[50]; var QualityTestResult: Record "Quality Test Result")
    begin
        QualityTestResult.SetRange("Item No.", ItemNo);
        if SerialNo <> '' then
            QualityTestResult.SetRange("Serial No.", SerialNo);
    end;

    procedure OpenTestRegistrationPage(ProductionOrderNo: Code[20]; OperationNo: Code[20]; TestCode: Code[20]; ItemNo: Code[20]; SerialNo: Code[50])
    var
        QualityTestReg: Page "Quality Test Registration";
    begin
        QualityTestReg.SetTestParameters(ProductionOrderNo, OperationNo, TestCode, ItemNo, SerialNo);
        QualityTestReg.RunModal();
    end;

    procedure AssignTestToSTS(var ShopTimeSheet: Record "Shop Time Sheet")
    var
        QualityTestAssignment: Record "Quality Test Assignment";
        Item: Record Item;
        WorkCenter: Record "Work Center";
        Model: Record Family;
        TestFound: Boolean;
        ItemFound: Boolean;
        WorkFound: Boolean;
        ModelFound: Boolean;
    begin
        if (ShopTimeSheet."Item No." = '') and
           (ShopTimeSheet."Work Center No." = '') and
           (ShopTimeSheet."Item Model No" = '')
        then
            exit;

        QualityTestAssignment.SetCurrentKey("No.");
        if QualityTestAssignment.FindSet() then
            repeat
                TestFound := true;
                ItemFound := false;
                ModelFound := false;
                WorkFound := false;

                if QualityTestAssignment."Item Filter" <> '' then begin
                    Item.SetView(QualityTestAssignment."Item Filter");
                    if item.findset() then
                        repeat
                            if item."No." = ShopTimeSheet."Item No." then begin
                                ItemFound := true;
                            end;
                        until item.Next() = 0;
                    TestFound := ItemFound;
                end;


                if (not TestFound) and (QualityTestAssignment."Model Filter" <> '') then begin
                    Model.SetView(QualityTestAssignment."Model Filter");
                    if Model.FindSet() then
                        repeat
                            if Model."No." = ShopTimeSheet."Item Model No" then begin
                                ModelFound := true
                            end;
                        until Model.Next() = 0;
                    TestFound := ModelFound;
                end;
                if (TestFound) and (QualityTestAssignment."Work Center Filter" <> '') then begin
                    WorkCenter.SetView(QualityTestAssignment."Work Center Filter");
                    if WorkCenter.FindSet() then
                        repeat
                            if WorkCenter."No." = ShopTimeSheet."Work Center No." then begin
                                WorkFound := true
                            end;
                        until WorkCenter.Next() = 0;
                    TestFound := WorkFound;
                end;
                if TestFound then begin
                    AssignTest(ShopTimeSheet, QualityTestAssignment);
                    // exit;
                end;
            until QualityTestAssignment.Next() = 0;
    end;

    local procedure AssignTest(var ShopTimeSheet: Record "Shop Time Sheet"; QualityTestAssignment: Record "Quality Test Assignment")
    begin
        ShopTimeSheet.validate("Test NO. Assigned", QualityTestAssignment."No.");
        ShopTimeSheet.Modify(true);
    end;

   
}