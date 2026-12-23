using ExplicitImports
using SrkMethodsForDegenerateLagrangianSystems
using Test

# Each name in an ignore tuple carries its owner in a comment.
const NON_PUBLIC_IMPORTS = (
    :LineBreak,  # Markdown
    :Paragraph  # Markdown
)
const NON_PUBLIC_QUALIFIED = (
    :Success,  # GeometricSolutions.ReturnCode
    :T        # GeometricSolutions.ReturnCode
)

# The package relies on implicit imports from CairoMakie, GeometricIntegrators,
# Logging, Markdown, and PoincareInvariants.
test_explicit_imports(SrkMethodsForDegenerateLagrangianSystems;
    no_implicit_imports = false,
    all_explicit_imports_are_public = (; ignore = NON_PUBLIC_IMPORTS),
    all_qualified_accesses_are_public = (; ignore = NON_PUBLIC_QUALIFIED))
