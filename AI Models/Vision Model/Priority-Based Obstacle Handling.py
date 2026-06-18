priority_map = {
"person": 100,
"bicycle": 90,
"motorcycle": 90,
"dog": 80,
"cat": 80,
"chair": 60,
"table": 60,
"bench": 50
}

def get_priority(class_name):

    return priority_map.get(class_name, 20)