// pageextension 50161 "ShopAsmWizard Launcher" extends "Shop Assembly Sheet Card"
// {
//     actions
//     {
//         addfirst(Processing)
//         {
//             action(OpenShopAssemblyWizard)
//             {
//                 ApplicationArea = All;
//                 Caption = 'Open Wizard';
//                 Image = Wizard;
//                 Promoted = true;
//                 Ellipsis = true;
//                 PromotedCategory = Process;

//                 trigger OnAction()
//                 var
//                     Wizard: Page "Shop Assembly Wizard";
//                     RecCopy: Record "Shop Time Sheet";
//                 begin
//                     RecCopy := Rec;
//                     Wizard.SetRecord(RecCopy);
//                     Wizard.RunModal();
//                     CurrPage.Update(false);
//                 end;
//             }
//         }
//     }
// }
