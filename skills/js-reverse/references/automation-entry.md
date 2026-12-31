# Automation Entry

Recommended opening sequence:

1. Open the page with `js-reverse_new_page` or `js-reverse_navigate_page`
2. `js-reverse_list_network_requests` to see recent requests
3. `js-reverse_get_request_initiator` to find the call stack
4. `js-reverse_list_scripts` to establish the script scope
5. `js-reverse_search_in_sources` to search for request paths, parameter names, function names
6. If necessary, `js-reverse_break_on_xhr` or `js-reverse_set_breakpoint_on_text`

By default, do not start by guessing how to patch `window`, `document`, `navigator`.

