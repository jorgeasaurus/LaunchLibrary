@{
    Severity     = @('Error', 'Warning')
    ExcludeRules = @(
        # The API accepts arbitrary documented query parameters as a hashtable.
        'PSUseDeclaredVarsMoreThanAssignments'
    )
}
