// codeunit 50102 "Quality Test Mgt."//to remove
// {
//     procedure GetTestsForItem(ItemNo: Code[20]; var QualityTest: Record "Quality Test")
//     var
//         Item: Record Item;
//         QualityTestAssignment: Record "Quality Test Assignment";
//     begin
//         if not Item.Get(ItemNo) then
//             exit;

//         // Get direct item assignments
//         QualityTestAssignment.SetRange("Entry Type", QualityTestAssignment."Entry Type"::Item);
//         QualityTestAssignment.SetRange("Item No", ItemNo);
//         AddTestsFromAssignments(QualityTestAssignment, QualityTest);

//         // Get item category assignments
//         QualityTestAssignment.SetRange("Entry Type", QualityTestAssignment."Entry Type"::"Item Category");
//         QualityTestAssignment.SetRange("Item Category", Item."Item Category Code");
//         AddTestsFromAssignments(QualityTestAssignment, QualityTest);
//     end;

//     procedure GetTestsForWorkCenter(WorkCenterNo: Code[20]; var QualityTest: Record "Quality Test")
//     var
//         QualityTestAssignment: Record "Quality Test Assignment";
//     begin
//         QualityTestAssignment.SetRange("Entry Type", QualityTestAssignment."Entry Type"::"Work Center");
//         QualityTestAssignment.SetRange("Work Center", WorkCenterNo);
//         AddTestsFromAssignments(QualityTestAssignment, QualityTest);
//     end;

//     // procedure GetTestsForOperation(RoutingNo: Code[20]; OperationNo: Code[20]; var QualityTest: Record "Quality Test")
//     // var
//     //     QualityTestAssignment: Record "Quality Test Assignment";
//     //     OperationKey: Code[30];
//     // begin
//     //     OperationKey := RoutingNo + '|' + OperationNo;
//     //     QualityTestAssignment.SetRange("Entry Type", QualityTestAssignment."Entry Type"::Operation);
//     //     QualityTestAssignment.SetRange("No.", OperationKey);
//     //     AddTestsFromAssignments(QualityTestAssignment, QualityTest);
//     // end;

//     local procedure AddTestsFromAssignments(var QualityTestAssignment: Record "Quality Test Assignment"; var QualityTest: Record "Quality Test")
//     begin
//         if QualityTestAssignment.FindSet() then
//             repeat
//                 if not QualityTest.Get(QualityTestAssignment."Test Code") then
//                     QualityTest.Init();
//                 QualityTest."Mandatory" := QualityTest."Mandatory" or QualityTestAssignment."Mandatory";
//                 if QualityTest."Frequency %" > QualityTestAssignment."Sampling Frequency %" then
//                     QualityTest."Frequency %" := QualityTestAssignment."Sampling Frequency %";
//                 if QualityTest.Insert() then;
//             until QualityTestAssignment.Next() = 0;
//     end;
// }