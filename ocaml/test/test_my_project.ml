let test_greet () =
  Alcotest.(check string)
    "greets by name" "Hello, Ada!" (My_project.greet "Ada")

let () =
  Alcotest.run "my_project"
    [ ("greet", [ Alcotest.test_case "greet" `Quick test_greet ]) ]
