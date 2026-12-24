from django import forms

# 4 MB: Vercel rechaza cuerpos de petición mayores de 4.5 MB, así que 4
# es el máximo portable entre plataformas (Render aceptaría más).
MAX_TAMANO_VOUCHER = 4 * 1024 * 1024  # 4 MB


class VoucherForm(forms.Form):
    """Subida de la captura de pantalla del pago Yape."""

    voucher = forms.ImageField(
        label='Captura del pago en Yape',
        help_text='Pantallazo donde se vea el importe y la operación (máx. 4 MB).',
    )

    def clean_voucher(self):
        archivo = self.cleaned_data['voucher']
        if archivo.size > MAX_TAMANO_VOUCHER:
            raise forms.ValidationError('La imagen pesa más de 4 MB.')
        return archivo
