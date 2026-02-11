const cds = require('@sap/cds');

module.exports = (req, res, next) => {
    // Check if user has required scope
    const requiredScopes = {
        'GET': ['Viewer'],
        'POST': ['Editor'],
        'PUT': ['Editor'],
        'DELETE': ['Administrator']
    };

    const method = req.method.toUpperCase();
    const userScopes = req.user?.scopes || [];

    if (requiredScopes[method]) {
        const hasRequiredScope = requiredScopes[method].some(scope => 
            userScopes.includes(`$XSAPPNAME.${scope}`)
        );

        if (!hasRequiredScope) {
            return res.status(403).json({ error: 'Insufficient permissions' });
        }
    }

    next();
};
